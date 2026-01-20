#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Select Similar Tool
Selects elements similar to the currently selected element.
"""

from pyrevit import revit, DB, UI
from pyrevit import script

# Get current selection
selection = revit.get_selection()
selected_ids = selection.GetElementIds()

if not selected_ids:
    script.get_logger().warning("No elements selected. Please select an element first.")
    return

# Get the first selected element
element_id = selected_ids[0]
element = revit.doc.GetElement(element_id)

# Use Revit's Select Similar command for efficiency
# This mimics the built-in "Select All Instances" but for similar
similar_ids = DB.ElementIdSet()

# For walls, select all walls; generalize as needed
if isinstance(element, DB.Wall):
    walls = DB.FilteredElementCollector(revit.doc) \
        .OfClass(DB.Wall) \
        .WhereElementIsNotElementType() \
        .ToElementIds()
    for wid in walls:
        similar_ids.Insert(wid)
elif isinstance(element, DB.Floor):
    floors = DB.FilteredElementCollector(revit.doc) \
        .OfClass(DB.Floor) \
        .WhereElementIsNotElementType() \
        .ToElementIds()
    for fid in floors:
        similar_ids.Insert(fid)
# Add more categories as needed

if similar_ids.Size > 0:
    selection.SetElementIds(similar_ids)
    script.get_logger().info("Selected {} similar elements".format(similar_ids.Size))
else:
    script.get_logger().warning("No similar elements found")