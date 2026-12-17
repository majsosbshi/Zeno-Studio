import json
import unittest
from pathlib import Path
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]

class ContractTests(unittest.TestCase):
    def load(self, path):
        return json.loads((ROOT / path).read_text(encoding="utf-8"))

    def test_scene_schema_and_example(self):
        schema = self.load("packages/scene-schema/scene.schema.json")
        Draft202012Validator.check_schema(schema)
        Draft202012Validator(schema).validate(self.load("examples/scene.example.json"))

    def test_timeline_schema_and_example(self):
        schema = self.load("packages/timeline-engine/timeline.schema.json")
        Draft202012Validator.check_schema(schema)
        Draft202012Validator(schema).validate(self.load("examples/timeline.example.json"))

    def test_invalid_duration_is_rejected(self):
        schema = self.load("packages/scene-schema/scene.schema.json")
        scene = self.load("examples/scene.example.json")
        scene["duration_seconds"] = 0
        self.assertFalse(Draft202012Validator(schema).is_valid(scene))

if __name__ == "__main__":
    unittest.main()
