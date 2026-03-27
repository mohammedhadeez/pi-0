#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Benchmark Script for PyRevit Tools
Run this outside Revit to test performance (using mock or real data).
"""

import time
import sys
import os

# Mock Revit API for testing (replace with actual in Revit)
class MockDB:
    class FilteredElementCollector:
        def __init__(self, doc, view_id):
            self.doc = doc
            self.view_id = view_id
        def OfCategory(self, cat):
            return self
        def WhereElementIsNotElementType(self):
            return self
        def ToElements(self):
            # Mock 100 walls
            return [f"Wall_{i}" for i in range(100)]

class MockRevit:
    doc = "MockDoc"
    def get_selection(self):
        return MockSelection()

class MockSelection:
    def SetElementIds(self, ids):
        pass

# Simulate the SelectAllWalls script
def select_all_walls():
    doc = MockRevit.doc
    view = "MockView"
    walls = MockDB.FilteredElementCollector(doc, view) \
        .OfCategory("OST_Walls") \
        .WhereElementIsNotElementType() \
        .ToElements()
    if walls:
        selection = [wall for wall in walls]  # Mock IDs
        MockRevit().get_selection().SetElementIds(selection)
        print(f"Selected {len(walls)} walls")

# Benchmark
if __name__ == "__main__":
    start = time.time()
    select_all_walls()
    end = time.time()
    print(f"Execution time: {end - start:.4f} seconds")