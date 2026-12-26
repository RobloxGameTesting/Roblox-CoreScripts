local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent

local dependencies = require(FriendsLanding.dependencies)
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Cryo = require(parent.Cryo)
local useDesignTokens = require(parent.Style).useDesignTokens

local ShowMoreButton = Roact.PureComponent:extend("ShowMoreButton")

local function fn() end

ShowMoreButton.defaultProps = {
	layoutOrder = 1,

	onSizeChange = fn,
	onActivated = fn,
	buttonHeight = 48,
}

ShowMoreButton.MAX_WIDTH = 640

function ShowMoreButton:init()
	self.state = { width = 100 }

	self.localization = { showMore = "Feature.Friends.Action.ShowMore" }

	function self.onChangeSize(guiObject)
		self:setState({
			width = math.min(self.props.maxWidth or ShowMoreButton.MAX_WIDTH, guiObject.AbsoluteSize.X),
		})

		self.props.onSizeChange(guiObject)
	end
end

function ShowMoreButton:render()
	return withLocalization(self.localization)(function(p)
		local buttonHeight = self.props.buttonHeight
		local udim = UDim2.new(0, self.state.width, 0, buttonHeight)

		return Roact.createFragment({
			showMoreContainer = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = self.props.layoutOrder,
				Size = UDim2.new(1, 0, 0, buttonHeight + 48),
				[Roact.Change.AbsoluteSize] = self.onChangeSize,
			}, {
				layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				showMore = Roact.createElement(Button, {
					buttonType = ButtonType.Secondary,
					onActivated = self.props.onActivated,
					size = udim,
					text = p.showMore,
				}),
			}),
		})
	end)
end

local function ShowMoreButtonWrapper(props)
	local designTokens = useDesignTokens()

	return Roact.createElement(
		ShowMoreButton,
		Cryo.Dictionary.join({
			maxWidth = designTokens.LuaApps.FriendsLanding.ShowMore.ButtonWidth,
			buttonHeight = designTokens.LuaApps.FriendsLanding.ShowMore.ButtonHeight,
		}, props)
	)
end

return ShowMoreButtonWrapper