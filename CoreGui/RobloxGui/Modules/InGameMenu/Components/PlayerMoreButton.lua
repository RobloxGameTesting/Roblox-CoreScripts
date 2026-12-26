local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local withStyle = UIBlox.Core.Style.withStyle

local Package = script.Parent.Parent
local FFlagLuaMenuPerfImprovements = require(Package.Flags.FFlagLuaMenuPerfImprovements)

local Assets = require(Package.Resources.Assets)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton

local PlayerMoreButton = Roact.PureComponent:extend("MoreButton")

PlayerMoreButton.validateProps = t.strictInterface({
	onActivated = t.callback,
	LayoutOrder = t.integer,
	userId = FFlagLuaMenuPerfImprovements and t.number or nil,
})

function PlayerMoreButton:init()
	if FFlagLuaMenuPerfImprovements then
		function self.onActivated()
			self.props.onActivated(self.props.userId)
		end
	end
end

function PlayerMoreButton:render()
	return withStyle(function(p)
		local onActivated = self.props.onActivated
		if FFlagLuaMenuPerfImprovements then
			onActivated = self.props.onActivated and self.onActivated or nil
		end
		return Roact.createElement(ImageSetButton, {
			Size = UDim2.new(0, 36, 0, 36),
			BackgroundTransparency = 1,
			Image = Assets.Images.MoreActions,
			ImageColor3 = p.Theme.IconEmphasis.Color,
			LayoutOrder = self.props.LayoutOrder,

			[Roact.Event.Activated] = onActivated,
		})
	end)
end

return PlayerMoreButton