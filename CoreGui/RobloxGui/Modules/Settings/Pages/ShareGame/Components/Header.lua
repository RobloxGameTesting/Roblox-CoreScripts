local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)

local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame
local Theme = require(RobloxGui.Modules.Settings.Theme)
local Constants = require(ShareGame.Constants)
local BackButton = require(ShareGame.Components.BackButton)
local SearchArea = require(ShareGame.Components.SearchArea)

local getTranslator = require(ShareGame.getTranslator)
local translator = getTranslator()

local Header = Roact.PureComponent:extend("Header")

function Header:render()
	local deviceLayout = self.props.deviceLayout
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder
	local zIndex = self.props.zIndex
	local closePage = self.props.closePage
	local searchAreaActive = self.props.searchAreaActive
	local analytics = self.props.analytics

	local toggleSearchIcon = self.props.toggleSearchIcon
	local iconType = self.props.iconType

	local entry = Constants.LayoutSpecific[deviceLayout]
	local flag = deviceLayout == Constants.DeviceLayout.DESKTOP

	local v = toggleSearchIcon and searchAreaActive

	local width
	if iconType == BackButton.IconType.None then
		width = entry.BACK_BUTTON_WIDTH
	else
		width = entry.BACK_BUTTON_MODAL_WIDTH
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = size,
		AnchorPoint = Vector2.new(0, 1),
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		Position = UDim2.new(0, 0, 0, 4),
	}, {
		Title = Roact.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Visible = not v,

			Position = UDim2.new(0.5, 0, 0.5, 0),
			Text = translator:FormatByKey("Feature.SettingsHub.Heading.InviteFriends"),
			TextSize = Theme.textSize(entry.PAGE_TITLE_TEXT_SIZE),
			TextColor3 = Constants.Color.WHITE,
			Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold"),
			ZIndex = zIndex,
		}),
		BackButton = Roact.createElement(BackButton, {
			visible = true,
			iconType = iconType,
			position = UDim2.new(0, 0, 0.5, 0),
			size = UDim2.new(
				0,
				width or entry.BACK_BUTTON_WIDTH,
				0,
				entry.BACK_BUTTON_HEIGHT
			),
			anchorPoint = Vector2.new(0, 0.5),
			zIndex = zIndex,
			onClick = closePage,
		}),
		SearchArea = Roact.createElement(SearchArea, {
			fullWidthSearchBar = toggleSearchIcon or not flag,
			searchBoxMargin = entry.SEARCH_BOX_MARGIN,
			anchorPoint = Vector2.new(1, 0.5),
			position = UDim2.new(1, 0, 0.5, 0),
			size = UDim2.new(1, -width, 1, 0),
			zIndex = zIndex,
			analytics = analytics,
		}),
	})
end

return Header