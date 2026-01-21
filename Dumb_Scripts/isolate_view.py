#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Isolate View Tool
Isolates the selected elements in the view.
"""

from pyrevit import revit, DB, UI

doc = revit.doc
view = doc.ActiveView
selection = revit.get_selection().GetElementIds()

if selection:
    with DB.Transaction(doc, "Isolate Selection") as t:
        t.Start()
        view.IsolateElementsTemporary(selection)
        t.Commit()
else:
    print("No selection")