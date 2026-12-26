local Foundation = script:FindFirstAncestor("Foundation")

local ShadowPreset = require(Foundation.Enums.ShadowPreset)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(script.Parent.Types)

local list = {
	{
		name = ShadowPreset.Raised100,
		layers = {
			{ blur = "100", spread = "0" },
			{ blur = "500", spread = "0" },
		},
	},
	{
		name = ShadowPreset.Raised300,
		layers = {
			{ blur = "100", spread = "0" },
			{ blur = "500", spread = "0" },
			{ blur = "800", spread = "0" },
			{ blur = "1400", spread = "0" },
		},
	},
	{
		name = ShadowPreset.Overlay100,
		layers = {
			{ offsetY = "50", blur = "100", spread = "-0.5" },
			{ offsetY = "250", blur = "500", spread = "-0.75" },
		},
	},
	{
		name = ShadowPreset.Overlay300,
		layers = {
			{ offsetY = "50", blur = "100", spread = "-0.5" },
			{ offsetY = "250", blur = "500", spread = "-0.75" },
			{ offsetY = "400", blur = "800", spread = "-1" },
			{ offsetY = "1200", blur = "1400", spread = "-1.5" },
		},
	},
}

local function sizeTokenField(p: string): string -- 2 equivalent calls inferred from this helper
	return `Size_{p}`
end

local function shadowAttributeName(a: string, b: string): string -- 2 equivalent calls inferred from this helper
	return `Shadow{a}Size{b}`
end

local function layerRule(tag: string, layer, p: number, size, color: Color3)
	local name = shadowAttributeName("Blur", layer.blur) -- inferred equivalent call

	local spread = math.floor(tonumber(layer.spread))

	local properties = {
		BlurRadius = "$" .. name,
		Color = color,
		Transparency = 0.92,
		Spread = UDim2.fromOffset(spread, spread),
		ZIndex = -p,
	}

	local attributes = {
		{ name = name, value = UDim.new(0, size[sizeTokenField(layer.blur)]) }, -- inferred equivalent call
	}

	if layer.offsetY ~= nil then
		local name2 = shadowAttributeName("Offset", layer.offsetY) -- inferred equivalent call
		properties.Offset = "$" .. name2
		table.insert(attributes, {
			name = name2,
			value = UDim2.fromOffset(0, size[sizeTokenField(layer.offsetY)]), -- inferred equivalent call
		})
	else
		properties.Offset = UDim2.new()
	end

	return {
		tag = tag,
		pseudo = "UIShadow",

		pseudoName = `{tag}-{p}`,
		properties = properties,
		attributes = attributes,
	}
end

local function shadowRules(p)
	local size = p.Size

	local color3 = p.Color.Common.Shadow.Color3
	local result = {}

	for _, item in list do
		local text = `shadow-{item.name}`
		local layers = item.layers

		local layerRule2 = layerRule(text, layers[1], 1, size, color3)

		if #layers > 1 then
			local children = {}
			for i = 2, #layers do
				table.insert(children, layerRule(text, layers[i], i, size, color3))
			end
			layerRule2.children = children
		end

		table.insert(result, layerRule2)
	end

	return result
end

return shadowRules