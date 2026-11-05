#!/usr/bin/env python3
"""Generate the PRIVATE demo seed for Zebra Guardian (spec section 5).

A modeled 90-day history, parameterized by public, non-identifying
facts only: an adult with celiac disease on a strictly gluten-free
diet, dinners weighted to a real household rotation (curries at
least twice a week, a bean dinner at least once a week), and the
household food rules (no seafood, no mushrooms, no canned chicken).

The ground-truth mechanism is the seed-42 public generator's,
unchanged: a severity 3-5 episode follows a risky meal (non-GF or
restaurant) with probability 0.55 starting 1-5 hours later, plus
about 12% mild noise symptoms. Detector behavior therefore stays
comparable between the public and private demos.

The medication is ONE daily slot with a generic placeholder label.
Real profile or medication details are never written here; they can
only enter through the local seed file channel in spec section 3.

Usage:
  python3 tool/generate_private_seed.py --seed 771203 \
      --end 2026-11-04 --public-seed assets/demo/seed_public.json \
      --out C:/path/to/local/seed_private.json

The output file is local-only build material: it replaces the
fixture placeholder asset for the demoPrivate build and is deleted
(or the placeholder restored) when the build finishes.
"""
import argparse
import json
import random
import uuid
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

DAYS = 90
NY = ZoneInfo("America/New_York")

GF_FOODS = {
    "breakfast": ["oatmeal with berries", "scrambled eggs", "Greek yogurt",
                  "banana", "corn grits"],
    "lunch": ["grilled chicken salad", "rice bowl with veggies",
              "corn tortilla tacos", "lentil soup"],
    "snack": ["apple", "almonds", "cheese stick", "rice cakes"],
}
GLUTEN_FOODS = ["wheat toast", "regular pasta", "flour tortilla",
                "dinner roll", "crackers", "cookie"]
RESTAURANTS = ["Bluebird Cafe", "Taco Libre", "Olive & Thyme",
               "Harbor Diner", "Noodle House"]
SYMPTOM_POOL = ["Bloating", "Abdominal pain", "Fatigue", "Brain fog",
                "Headache", "Skin issues", "Bathroom urgency"]

CURRIES = [
    ["chickpea and tomato curry", "rice"],
    ["thai red bean curry", "rice"],
]
BEAN_DINNERS = [
    ["taco bean soup", "GF tortilla chips"],
    ["bean enchilada skillet", "corn tortillas"],
    ["black bean burrito bowl", "rice"],
    ["white bean and tomato soup", "GF cornbread"],
]
FAMILY_DINNERS = [
    ["herb roast chicken", "mashed potatoes", "roasted vegetables"],
    ["GF spaghetti", "meatballs", "marinara"],
    ["chicken enchiladas", "spanish rice", "refried beans"],
    ["GF lasagna", "caesar salad"],
    ["bbq chicken", "baked beans", "corn on the cob"],
    ["pot roast", "potatoes", "carrots"],
    ["chicken stir fry", "rice"],
    ["turkey meatballs", "GF pasta"],
]
BANNED = ["salmon", "shrimp", "fish", "tuna", "crab", "lobster", "prawn",
          "clam", "mussel", "oyster", "scallop", "squid", "anchovy",
          "mushroom", "canned chicken"]
MED_NAME = "Daily medication"
MED_DOSE = "1 tablet"


def new_id(rng):
    return str(uuid.UUID(int=rng.getrandbits(128), version=4))


def iso_utc(dt):
    u = dt.astimezone(timezone.utc)
    return u.strftime("%Y-%m-%dT%H:%M:%S.") + f"{u.microsecond // 1000:03d}Z"


def planned_dinner(day_index, date):
    """Dinner rotation: Mon = Indian curry, Thu = Thai curry,
    Tue = bean dinner, other days cycle the family rotation. That
    guarantees at least 2 curries and 1 bean dinner in every
    Mon-Sun week, and in every rolling 7-day window."""
    weekday = date.weekday()  # Mon=0
    if weekday == 0:
        return list(CURRIES[0])
    if weekday == 3:
        return list(CURRIES[1])
    if weekday == 1:
        return list(BEAN_DINNERS[(day_index // 7) % len(BEAN_DINNERS)])
    return list(FAMILY_DINNERS[day_index % len(FAMILY_DINNERS)])


def generate(seed, end_date):
    rng = random.Random(seed)
    meals, symptoms, meds = [], [], []

    def foods_for(mtype, gluten_free):
        pool = GF_FOODS[mtype]
        picked = set()
        target = 2 + rng.randrange(2)
        while len(picked) < target:
            picked.add(pool[rng.randrange(len(pool))])
        if not gluten_free:
            picked.add(GLUTEN_FOODS[rng.randrange(len(GLUTEN_FOODS))])
        return list(picked)

    def add_meal(mtype, hour, minute, date, day_index):
        if mtype == "dinner":
            # The rotation's curry and bean nights (Mon/Tue/Thu) are
            # home dinners by plan; other nights may go out.
            ate_out = date.weekday() not in (0, 1, 3) and rng.random() < 0.10
            if ate_out:
                gluten_free = rng.random() < 0.55
                foods = foods_for("lunch", gluten_free)
                notes = f"Restaurant: {RESTAURANTS[rng.randrange(len(RESTAURANTS))]}"
            else:
                foods = planned_dinner(day_index, date)
                # Rare suspected exposure at home (cross-contact):
                # the food stays the planned dinner, the flag flips.
                gluten_free = rng.random() >= 0.08
                notes = "" if gluten_free else "Suspected exposure"
        else:
            ate_out = rng.random() < 0.22
            gluten_free = rng.random() < (0.55 if ate_out else 0.88)
            foods = foods_for(mtype, gluten_free)
            notes = (f"Restaurant: {RESTAURANTS[rng.randrange(len(RESTAURANTS))]}"
                     if ate_out else "")
        ts = datetime(date.year, date.month, date.day, hour,
                      minute + rng.randrange(20), tzinfo=NY)
        meal = {
            "id": new_id(rng), "timestamp": iso_utc(ts),
            "mealType": mtype, "foods": foods,
            "glutenFree": gluten_free, "ateOut": ate_out,
            "notes": notes, "_dt": ts,
        }
        meals.append(meal)
        return meal

    for d in range(DAYS - 1, -1, -1):
        date = end_date - timedelta(days=d)
        day_index = DAYS - 1 - d
        day_meals = [
            add_meal("breakfast", 8, 0, date, day_index),
            add_meal("lunch", 12, 30, date, day_index),
        ]
        if rng.random() < 0.5:
            day_meals.append(add_meal("snack", 15, 0, date, day_index))
        day_meals.append(add_meal("dinner", 18, 30, date, day_index))

        for meal in day_meals:
            risky = (not meal["glutenFree"]) or meal["ateOut"]
            if risky and rng.random() < 0.55:
                ts = meal["_dt"] + timedelta(minutes=60 + rng.randrange(241))
                symptoms.append({
                    "id": new_id(rng), "timestamp": iso_utc(ts),
                    "symptom": SYMPTOM_POOL[rng.randrange(len(SYMPTOM_POOL))],
                    "severity": 3 + rng.randrange(3), "notes": "",
                    "_dt": ts,
                })
        if rng.random() < 0.12:
            ts = datetime(date.year, date.month, date.day,
                          rng.randrange(24), tzinfo=NY)
            symptoms.append({
                "id": new_id(rng), "timestamp": iso_utc(ts),
                "symptom": SYMPTOM_POOL[rng.randrange(len(SYMPTOM_POOL))],
                "severity": 1 + rng.randrange(2), "notes": "", "_dt": ts,
            })
        med_ts = datetime(date.year, date.month, date.day, 8, 5, tzinfo=NY)
        meds.append({
            "id": new_id(rng), "timestamp": iso_utc(med_ts),
            "name": MED_NAME, "dose": MED_DOSE, "notes": "",
            "status": "taken", "_dt": med_ts,
        })

    meals.sort(key=lambda m: m["_dt"])
    symptoms.sort(key=lambda s: s["_dt"])
    meds.sort(key=lambda m: m["_dt"])
    return meals, symptoms, meds


def strip_private(rows):
    return [{k: v for k, v in r.items() if not k.startswith("_")} for r in rows]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--end", required=True, help="last day, YYYY-MM-DD")
    ap.add_argument("--public-seed", required=True,
                    help="seed_public.json, source of recipes and pantry")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    assert args.seed != 42, "private seed must not reuse the public seed 42"

    end = datetime.strptime(args.end, "%Y-%m-%d").date()
    meals, symptoms, meds = generate(args.seed, end)

    # Household-rule and rotation audits.
    all_foods = [f.lower() for m in meals for f in m["foods"]]
    for banned in BANNED:
        assert not any(banned in f for f in all_foods), f"banned food: {banned}"
    dinners = [m for m in meals if m["mealType"] == "dinner" and not m["ateOut"]]
    by_day = {}
    for m in dinners:
        day = m["_dt"].date()
        by_day.setdefault(day, []).append(" ".join(m["foods"]).lower())
    days_sorted = sorted(by_day)
    for i in range(len(days_sorted) - 6):
        window = [" ".join(by_day[d]) for d in days_sorted[i:i + 7]
                  for _ in by_day[d]]
        curries = sum(1 for w in window if "curry" in w)
        beans = sum(1 for w in window
                    if any(b in w for b in ("bean soup", "enchilada skillet",
                                            "burrito bowl", "bean and tomato")))
        assert curries >= 2, f"week at {days_sorted[i]}: only {curries} curries"
        assert beans >= 1, f"week at {days_sorted[i]}: no bean dinner"

    public = json.loads(Path(args.public_seed).read_text(encoding="utf-8"))
    seed_data = {
        "demoPersona": "Modeled demo (private)",
        "symptoms": strip_private(symptoms),
        "meals": strip_private(meals),
        "medications": strip_private(meds),
        "vitals": [],
        "profile": {
            "packId": "celiac",
            "allergenKeys": ["gluten", "wheat"],
            "customAllergens": [],
        },
        "productCache": [],
        "favorites": [],
        "watchedTriggers": [],
        "pantryItems": public["pantryItems"],
        "medicationSchedules": [
            {
                "id": "demo-schedule-daily-medication",
                "name": MED_NAME,
                "dose": MED_DOSE,
                "times": ["08:05"],
                "glutenStatus": "not_checked",
                "active": True,
                "createdAt": strip_private(meals)[0]["timestamp"],
                "photoId": None,
            }
        ],
        "recipes": public["recipes"],
        "trustedProducts": [],
        "careTeam": [],
        "photos": [],
    }
    out = Path(args.out)
    out.write_text(json.dumps(seed_data, indent=1), encoding="utf-8")
    episodes = sum(1 for s in symptoms if s["severity"] >= 3)
    print(f"seed={args.seed} end={args.end} meals={len(meals)} "
          f"symptoms={len(symptoms)} (episodes>=3: {episodes}) "
          f"meds={len(meds)} -> {out} ({out.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
