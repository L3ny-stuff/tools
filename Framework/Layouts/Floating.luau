-- Leave space beside the window for the detached navigation when possible.
-- Small screens fall back to a regular dock so the panel cannot cover the page.
return table.freeze({dock = "Outside", gap = 12, threshold = 428, centerWithDock = true})
