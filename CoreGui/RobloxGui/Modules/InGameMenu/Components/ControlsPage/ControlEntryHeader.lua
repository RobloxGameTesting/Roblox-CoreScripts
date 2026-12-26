local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent

local GlobalConfig = require(Package.GlobalConfig)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local withLocalization = require(Package.Localization.withLocalization)

local strictInterface = t.strictInterface({
	title = t.string,
	LayoutOrder = t.integer,
})

local function ControlEntry(entry)
	if GlobalConfig.propValidation then
		assert(strictInterface(entry))
	end

	return withLocalization({ title = entry.title })(function(p)
		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 45),
			BackgroundTransparency = 1,
			LayoutOrder = entry.LayoutOrder,
		}, {
			HeaderText = Roact.createElement(ThemedTextLabel, {
				fontKey = "CaptionHeader",
				themeKey = "TextMuted",

				Text = p.title,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 0, 0, 20),
				Size = UDim2.new(1, 0, 0, 17),
			}),
		})
	end)
end

return ControlEntry