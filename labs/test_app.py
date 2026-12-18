"""Unit tests for the training application."""

import unittest

from app import add


class TestApplication(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(10, 20), 30)


if __name__ == "__main__":
    unittest.main()
