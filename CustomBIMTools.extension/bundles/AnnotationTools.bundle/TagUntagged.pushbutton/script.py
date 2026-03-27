#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Tag Untagged Tool
Tags untagged elements (e.g., walls) in the active view.
"""

from pyrevit import revit, DB, UI
from pyrevit import script

doc = revit.doc
view = doc.ActiveView

# Get untagged walls (example; expand to other categories)
walls = DB.FilteredElementCollector(doc, view.Id) \
    .OfCategory(DB.BuiltInCategory.OST_Walls) \
    .WhereElementIsNotElementType() \
    .ToElements()

tagged_count = 0
with DB.Transaction(doc, "Tag Untagged Walls") as t:
    t.Start()
    for wall in walls:
        # Check if already tagged
        tags = DB.FilteredElementCollector(doc, view.Id) \
            .OfCategory(DB.BuiltInCategory.OST_WallTags) \
            .WhereElementIsNotElementType() \
            .ToElements()
        is_tagged = any(tag.GetTaggedElementId() == wall.Id for tag in tags)
        if not is_tagged:
            # Create a tag (simplified; assumes tag family exists)
            tag_type_id = doc.GetDefaultElementTypeId(DB.ElementTypeGroup.WallTagType)
            if tag_type_id != DB.ElementId.InvalidElementId:
                tag = doc.Create.NewTag(view, wall, False, DB.TagMode.TM_ADDBY_CATEGORY, DB.TagOrientation.Horizontal, wall.Location.Point)
                tagged_count += 1
    t.Commit()

script.get_logger().info("Tagged {} untagged walls".format(tagged_count))