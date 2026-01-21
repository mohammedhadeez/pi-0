#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Select Similar Tool
Selects elements similar to the currently selected element.
"""

import sys
from pyrevit import revit, DB, UI
from pyrevit import script

# Get current selection
selection = revit.get_selection()
selected_ids = selection.GetElementIds()

if not selected_ids:
    script.get_logger().warning("No elements selected. Please select an element first.")
    sys.exit()

# Identify unique categories from selection to optimize queries
categories_to_select = set()
for eid in selected_ids:
    element = revit.doc.GetElement(eid)
    if element and element.Category:
        # We store Category Id to handle multiple elements of same category efficiently
        categories_to_select.add(element.Category.Id)

if not categories_to_select:
    script.get_logger().warning("Selected elements do not have valid categories.")
    sys.exit()

# Collect all similar elements
# Using a Python set to avoid duplicates if multiple strategies overlap (though here we split by category)
# We will convert to List[ElementId] at the end
final_selection_ids = []

for cat_id in categories_to_select:
    # Use FilteredElementCollector with OfCategoryId for generic handling
    # This is faster than checking isinstance for every possible class
    collector = DB.FilteredElementCollector(revit.doc)\
        .OfCategoryId(cat_id)\
        .WhereElementIsNotElementType()

    # Directly get IDs (returns ICollection<ElementId>)
    ids = collector.ToElementIds()

    # Extend our list.
    # ToElementIds() returns a .NET collection, we can iterate it in Python to add to our list
    # OR if we want to be super fast and avoid Python loops for huge sets, we might want to keep them as .NET collections
    # But since we need to merge results from multiple categories, we likely need to combine them.
    # Given the optimization goal is removing the insertion loop:
    # Converting a .NET collection to a Python list `list(ids)` is fast,
    # but `final_selection_ids.extend(ids)` is also reasonably fast.
    final_selection_ids.extend(ids)

if final_selection_ids:
    selection.SetElementIds(final_selection_ids)
    script.get_logger().info("Selected {} similar elements".format(len(final_selection_ids)))
else:
    script.get_logger().warning("No similar elements found")
