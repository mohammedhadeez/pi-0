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

# Get the category of the selected element to generalize selection
category = element.Category
similar_ids = DB.ElementIdSet()

if category:
    # Find all elements of the same category using a collector
    collector = DB.FilteredElementCollector(revit.doc, revit.doc.ActiveView.Id) \
        .OfCategoryId(category.Id) \
        .WhereElementIsNotElementType() \
        .ToElementIds()

    # Populate the ElementIdSet from the collector results
    similar_ids = DB.ElementIdSet(collector)

if similar_ids.Size > 0:
    selection.SetElementIds(similar_ids)
    script.get_logger().info("Selected {} similar elements".format(similar_ids.Size))
else:
    script.get_logger().warning("No similar elements found")
