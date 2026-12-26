local enum = {
	XSmall = "XSmall",
	Small = "Small",
	Medium = "Medium",
	Large = "Large",
	XLarge = "XLarge",
	X2Large = "X2Large",
	Landscape = "Landscape",
	Portrait = "Portrait",
}

local sizesMinMax = {
	[enum.XSmall] = { Key = enum.XSmall, size = enum.XSmall, minWidth = 320, maxWidth = 360 },
	[enum.Small] = { Key = enum.Small, size = enum.Small, minWidth = 361, maxWidth = 600 },
	[enum.Medium] = { Key = enum.Medium, size = enum.Medium, minWidth = 601, maxWidth = 1140 },
	[enum.Large] = { Key = enum.Large, size = enum.Large, minWidth = 1141, maxWidth = 1520 },
	[enum.XLarge] = { Key = enum.XLarge, size = enum.XLarge, minWidth = 1521, maxWidth = 1920 },
	[enum.X2Large] = { Key = enum.X2Large, size = enum.X2Large, minWidth = 1920, maxWidth = 4096 },
}
local sizes = {
	[enum.XSmall] = { Key = enum.XSmall, size = enum.XSmall, maxWidth = 360 },
	[enum.Small] = { Key = enum.Small, size = enum.Small, maxWidth = 600 },
	[enum.Medium] = { Key = enum.Medium, size = enum.Medium, maxWidth = 1140 },
	[enum.Large] = { Key = enum.Large, size = enum.Large, maxWidth = 1520 },
	[enum.XLarge] = { Key = enum.XLarge, size = enum.XLarge, maxWidth = 1920 },
	[enum.X2Large] = { Key = enum.X2Large, size = enum.X2Large, maxWidth = 4096 },
}

local sizesMinMaxY = {
	[enum.XSmall] = { Key = enum.XSmall, size = enum.XSmall, minHeight = 320, maxHeight = 360 },
	[enum.Small] = { Key = enum.Small, size = enum.Small, minHeight = 361, maxHeight = 600 },
	[enum.Medium] = { Key = enum.Medium, size = enum.Medium, minHeight = 601, maxHeight = 1140 },
	[enum.Large] = { Key = enum.Large, size = enum.Large, minHeight = 1141, maxHeight = 1520 },
	[enum.XLarge] = { Key = enum.XLarge, size = enum.XLarge, minHeight = 1521, maxHeight = 1920 },
	[enum.X2Large] = { Key = enum.X2Large, size = enum.X2Large, minHeight = 1920, maxHeight = 4096 },
}
local sizesY = {
	[enum.XSmall] = { Key = enum.XSmall, size = enum.XSmall, maxHeight = 360 },
	[enum.Small] = { Key = enum.Small, size = enum.Small, maxHeight = 600 },
	[enum.Medium] = { Key = enum.Medium, size = enum.Medium, maxHeight = 1140 },
	[enum.Large] = { Key = enum.Large, size = enum.Large, maxHeight = 1520 },
	[enum.XLarge] = { Key = enum.XLarge, size = enum.XLarge, maxHeight = 1920 },
	[enum.X2Large] = { Key = enum.X2Large, size = enum.X2Large, maxHeight = 4096 },
}

local orientation = {
	{ Key = enum.Landscape, minRatio = 1 },
	{ Key = enum.Portrait, minRatio = 0 },
}

local default = {
	sizes[enum.XSmall],
	sizes[enum.Small],
	sizes[enum.Medium],
	sizes[enum.Large],
	sizes[enum.XLarge],
	sizes[enum.X2Large],
}

local y = {
	sizesY[enum.XSmall],
	sizesY[enum.Small],
	sizesY[enum.Medium],
	sizesY[enum.Large],
	sizesY[enum.XLarge],
	sizesY[enum.X2Large],
}

local keyIndex = {}
for k, v in default do
	keyIndex[v.Key] = k
end

return {
	Enum = enum,
	sizes = sizes,
	sizesMinMax = sizesMinMax,
	sizesY = sizesY,
	sizesMinMaxY = sizesMinMaxY,
	rules = {
		default = default,
		Y = y,
		Orientation = orientation,
	},
	keyIndex = keyIndex,
	getMinWidthFor = function(key)
		local entry = sizesMinMax[key]
		if entry == nil then
			return 0
		end
		return entry.minWidth
	end,
	getMinHeightFor = function(key)
		local entry = sizesMinMaxY[key]
		if entry == nil then
			return 0
		end
		return entry.minHeight
	end,
}