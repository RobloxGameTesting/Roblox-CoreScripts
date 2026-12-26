local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent
local GlobalConfig = require(Package.GlobalConfig)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local withLocalization = require(Package.Localization.withLocalization)

local strictInterface = t.strictInterface({
	AnchorPoint = t.optional(t.Vector2),
	Position = t.optional(t.UDim2),
	Size = t.optional(t.UDim2),
	localizationKey = t.string,
	LayoutOrder = t.optional(t.number),
})

return function(props)
	if GlobalConfig.propValidation then
		assert(strictInterface(props))
	end

	return withLocalization({ text = props.localizationKey })(function(p)
		return Roact.createElement(ThemedTextLabel, {
			fontKey = "Body",
			themeKey = "TextDefault",
			LayoutOrder = props.LayoutOrder,
			AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
			Position = props.Position or UDim2.new(0, 0, 0.5, 0),
			Size = props.Size or UDim2.new(1, -72, 0.5, 0),
			Text = p.text,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	end)
end