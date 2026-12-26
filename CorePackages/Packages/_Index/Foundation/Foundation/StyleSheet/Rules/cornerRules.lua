local Foundation = script:FindFirstAncestor("Foundation")

local CornerProperty = require(Foundation.Enums.CornerProperty)
local Types = require(script.Parent.Types)

local udim = UDim.new(0, 0)

local items = {
	CornerProperty.TopLeft,
	CornerProperty.TopRight,
	CornerProperty.BottomRight,
	CornerProperty.BottomLeft,
}

local v = {
	["top-left"] = CornerProperty.TopLeft,
	["top-right"] = CornerProperty.TopRight,
	["bottom-right"] = CornerProperty.BottomRight,
	["bottom-left"] = CornerProperty.BottomLeft,
}

local v2 = {
	top = { CornerProperty.TopLeft, CornerProperty.TopRight },
	bottom = { CornerProperty.BottomLeft, CornerProperty.BottomRight },
	left = { CornerProperty.TopLeft, CornerProperty.BottomLeft },
	right = { CornerProperty.TopRight, CornerProperty.BottomRight },
}

local function cornerProperties(p, items) -- 4 equivalent calls inferred from this helper
	local result = {}
	for _, item in items do
		result[item] = p
	end
	return result
end

local function zeroedBaseline(tag: string) -- 2 equivalent calls inferred from this helper
	return {
		tag = tag,
		pseudo = "UICorner",
		priority = 0,
		properties = cornerProperties(udim, items), -- inferred equivalent call
	}
end

local function cornerRules(items2, callback)
	local result = {}

	for _, item in items2 do
		local result2 = callback(item)
		local cornerValue = result2.cornerValue
		local attributes = result2.attributes

		table.insert(result, {
			tag = `radius-{item.name}`,
			pseudo = "UICorner",
			priority = 1,
			properties = cornerProperties(cornerValue, items), -- inferred equivalent call
			attributes = attributes,
		})

		for k, items3 in v2 do
			local tag = `radius-{k}-{item.name}`
			table.insert(result, {
				tag = tag,
				pseudo = "UICorner",
				priority = 2,
				properties = cornerProperties(cornerValue, items3), -- inferred equivalent call
				attributes = attributes,
				children = { zeroedBaseline(tag) }, -- inferred equivalent call
			})
		end

		for k, v3 in v do
			local tag = `radius-{k}-{item.name}`
			table.insert(result, {
				tag = tag,
				pseudo = "UICorner",
				priority = 3,
				properties = cornerProperties(cornerValue, { v3 }), -- inferred equivalent call
				attributes = attributes,
				children = { zeroedBaseline(tag) }, -- inferred equivalent call
			})
		end
	end

	return result
end

return cornerRules