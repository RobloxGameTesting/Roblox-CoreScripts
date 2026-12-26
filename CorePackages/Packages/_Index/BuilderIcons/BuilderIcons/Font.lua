local parent = script.Parent
local BuilderIconsFallback = require(parent.BuilderIconsFallback)

local text = `rbxassetid://{BuilderIconsFallback}`

return {
	Regular = Font.new(
		"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",
		Enum.FontWeight.Regular
	),
	Filled = Font.new(
		"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json",
		Enum.FontWeight.Bold
	),
	Fallback = {
		Regular = Font.new(text, Enum.FontWeight.Regular),
		Filled = Font.new(text, Enum.FontWeight.Bold),
	},
}