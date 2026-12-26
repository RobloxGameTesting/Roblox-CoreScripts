local Foundation = script:FindFirstAncestor("Foundation")

local ElevationLayer = require(Foundation.Enums.ElevationLayer)
local Flags = require(Foundation.Utility.Flags)

local v = if Flags.FoundationFloatingElevationLayer
	then {
		[ElevationLayer.Popover] = { start = 4, finish = 99, step = 1 },

		[ElevationLayer.Floating] = { start = 100, finish = 199, step = 10 },
		[ElevationLayer.Drawer] = { start = 200, finish = 299, step = 10 },
		[ElevationLayer.Sheet] = { start = 300, finish = 399, step = 10 },
		[ElevationLayer.Dialog] = { start = 400, finish = 499, step = 10 },
		[ElevationLayer.Notification] = {
			start = 600,
			finish = 699,
			step = 1,
		},
	}
	else {
		[ElevationLayer.Popover] = { start = 4, finish = 99, step = 1 },
		[ElevationLayer.Drawer] = { start = 100, finish = 199, step = 10 },
		[ElevationLayer.Sheet] = { start = 200, finish = 299, step = 10 },
		[ElevationLayer.Dialog] = { start = 300, finish = 399, step = 10 },

		[ElevationLayer.Notification] = { start = 400, finish = 499, step = 1 },
		[ElevationLayer.Floating] = { start = 500, finish = 599, step = 10 },
	}

local function getRelativeIndex(p)
	local entry = v[p.layer]
	return p.zIndex - entry.start
end

return {
	ELEVATION_LAYERS = v,
	getRelativeIndex = getRelativeIndex,
}