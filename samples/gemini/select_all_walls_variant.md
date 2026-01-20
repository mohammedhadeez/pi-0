# Gemini-Generated Select All Walls Variant

This is a sample script generated using Gemini, optimized for memory usage.

```python
#!/usr/bin/env python
# Optimized for low memory
from pyrevit import revit, DB

doc = revit.doc
view = doc.ActiveView
walls = DB.FilteredElementCollector(doc, view.Id).OfCategory(DB.BuiltInCategory.OST_Walls).WhereElementIsNotElementType().ToElementIds()
revit.get_selection().SetElementIds(walls)
```