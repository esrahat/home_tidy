"""End-to-end tests over the HTTP surface."""
import pytest


class TestAuth:
    async def test_registering_creates_zones_and_preferences(self, auth_client):
        zones = (await auth_client.get("/zones")).json()
        assert len(zones) == 6
        assert {z["id"] for z in zones} >= {"kitchen", "bathroom", "bedroom"}

        prefs = (await auth_client.get("/preferences")).json()
        assert prefs["mode"] == "fresh"
        assert prefs["preferredMinutesMax"] == 20

    async def test_the_same_email_cannot_register_twice(self, client):
        body = {"email": "dup@example.com", "password": "StrongPass123"}
        assert (await client.post("/auth/register", json=body)).status_code == 201
        assert (await client.post("/auth/register", json=body)).status_code == 409

    async def test_a_wrong_password_is_rejected(self, client):
        await client.post(
            "/auth/register",
            json={"email": "pw@example.com", "password": "StrongPass123"},
        )
        res = await client.post(
            "/auth/login", json={"email": "pw@example.com", "password": "wrong"}
        )
        assert res.status_code == 401

    async def test_protected_routes_refuse_anonymous_callers(self, client):
        client.headers.pop("Authorization", None)
        for path in ["/zones", "/tasks", "/preferences", "/recommendations/next"]:
            assert (await client.get(path)).status_code == 401

    async def test_a_forged_token_is_refused(self, client):
        client.headers["Authorization"] = "Bearer not.a.real.token"
        assert (await client.get("/zones")).status_code == 401


class TestCatalogue:
    async def test_tasks_are_seeded_and_filterable(self, auth_client):
        all_tasks = (await auth_client.get("/tasks")).json()
        assert len(all_tasks) == 13

        kitchen = (await auth_client.get("/tasks?zone=kitchen")).json()
        assert {t["zoneId"] for t in kitchen} == {"kitchen"}

        hotel = (await auth_client.get("/tasks?category=hotel")).json()
        assert len(hotel) == 3

    async def test_the_json_shape_matches_the_flutter_model(self, auth_client):
        task = (await auth_client.get("/tasks")).json()[0]
        # Flutter's Task.fromJson reads exactly these camelCase keys.
        for key in ["id", "title", "zoneId", "minutes", "energy", "steps",
                    "tags", "impactScore", "cooldownHours", "category"]:
            assert key in task, f"missing {key}"

    async def test_preferences_round_trip(self, auth_client):
        payload = {
            "selectedWindows": ["morning"],
            "energyByWindow": {"morning": "high"},
            "preferredMinutesMin": 5,
            "preferredMinutesMax": 15,
            "priorityZones": ["bathroom"],
            "hasKids": True,
            "hasPets": False,
            "messBaseline": "high",
            "notificationsEnabled": False,
            "mode": "hotel",
        }
        saved = (await auth_client.put("/preferences", json=payload)).json()
        assert saved["mode"] == "hotel"
        assert saved["hasKids"] is True
        again = (await auth_client.get("/preferences")).json()
        assert again == saved


class TestCompletions:
    async def test_completing_a_task_refreshes_its_zone(self, auth_client):
        before = [z for z in (await auth_client.get("/zones")).json()
                  if z["id"] == "kitchen"][0]
        res = await auth_client.post(
            "/completions", json={"taskId": "kitchen_2", "actualMinutes": 4}
        )
        assert res.status_code == 201
        assert res.json()["zoneId"] == "kitchen"

        after = [z for z in (await auth_client.get("/zones")).json()
                 if z["id"] == "kitchen"][0]
        assert after["statusScore"] > before["statusScore"]
        assert after["lastCompletedAt"] is not None

    async def test_an_unknown_task_cannot_be_completed(self, auth_client):
        res = await auth_client.post("/completions", json={"taskId": "nope"})
        assert res.status_code == 404

    async def test_history_comes_back_newest_first(self, auth_client):
        for task_id in ["kitchen_1", "bedroom_1", "bathroom_1"]:
            await auth_client.post("/completions", json={"taskId": task_id})
        history = (await auth_client.get("/completions")).json()
        assert len(history) == 3
        stamps = [h["completedAt"] for h in history]
        assert stamps == sorted(stamps, reverse=True)

    async def test_one_users_history_is_invisible_to_another(self, auth_client, client):
        await auth_client.post("/completions", json={"taskId": "kitchen_1"})
        res = await client.post(
            "/auth/register",
            json={"email": "other@example.com", "password": "StrongPass123"},
        )
        other_token = res.json()["accessToken"]
        res = await client.get(
            "/completions", headers={"Authorization": f"Bearer {other_token}"}
        )
        assert res.json() == []


class TestRecommendations:
    async def test_a_task_is_recommended_with_a_reason(self, auth_client):
        res = (await auth_client.get("/recommendations/next?window=midday")).json()
        assert res["task"] is not None
        assert res["reason"] == "best_match"
        assert res["window"] == "midday"

    async def test_a_completed_task_is_not_recommended_again(self, auth_client):
        first = (await auth_client.get("/recommendations/next?window=midday")).json()
        task_id = first["task"]["id"]
        await auth_client.post("/completions", json={"taskId": task_id})
        second = (await auth_client.get("/recommendations/next?window=midday")).json()
        assert second["task"] is None or second["task"]["id"] != task_id

    async def test_hotel_mode_recommends_a_deep_clean_task(self, auth_client):
        """Regression for the mode mismatch that returned nothing at all."""
        await auth_client.put(
            "/preferences",
            json={
                "selectedWindows": ["midday"],
                "energyByWindow": {"midday": "medium"},
                "preferredMinutesMin": 2,
                "preferredMinutesMax": 20,
                "priorityZones": ["kitchen"],
                "mode": "hotel",
            },
        )
        res = (await auth_client.get("/recommendations/next?window=midday")).json()
        assert res["task"] is not None
        assert res["task"]["category"] == "hotel"

    async def test_alternatives_exclude_the_current_task(self, auth_client):
        res = (await auth_client.get(
            "/recommendations/alternatives?exclude=kitchen_1&limit=3"
        )).json()
        assert len(res) <= 3
        assert all(t["id"] != "kitchen_1" for t in res)


class TestGraphQL:
    async def test_zones_and_completions_through_graphql(self, auth_client):
        await auth_client.post("/completions", json={"taskId": "kitchen_1"})
        res = await auth_client.post(
            "/graphql",
            json={"query": "{ zones { id name } completions(limit: 5) { taskId } }"},
        )
        data = res.json()["data"]
        assert len(data["zones"]) == 6
        assert data["completions"][0]["taskId"] == "kitchen_1"

    async def test_graphql_needs_the_same_token_as_rest(self, client):
        client.headers.pop("Authorization", None)
        res = await client.post("/graphql", json={"query": "{ zones { id } }"})
        assert res.status_code == 401


class TestMeta:
    async def test_health_reports_the_database(self, client):
        body = (await client.get("/health")).json()
        assert body["status"] == "ok"
        assert body["database"] == "up"
