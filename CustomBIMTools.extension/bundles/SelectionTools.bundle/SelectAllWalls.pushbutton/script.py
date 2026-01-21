#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Select All Walls Tool
Efficiently selects all walls in the active view.
"""

from pyrevit import revit, DB, UI
from pyrevit import script

# Get the current document and view
doc = revit.doc
view = doc.ActiveView

# Use FilteredElementCollector for efficiency
walls = DB.FilteredElementCollector(doc, view.Id) \
    .OfCategory(DB.BuiltInCategory.OST_Walls) \
    .WhereElementIsNotElementType() \
    .ToElements()

# Select the walls
if walls:
    selection = [wall.Id for wall in walls]
    revit.get_selection().SetElementIds(DB.Collection[DB.ElementId](selection))
    script.get_logger().info("Selected {} walls".format(len(walls)))
else:
    script.get_logger().warning("No walls found in the current view")