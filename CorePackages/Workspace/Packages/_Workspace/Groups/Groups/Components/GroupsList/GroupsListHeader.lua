local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local AppHeaderBar = require(parent.AppHeaderBar)

local TextKeys = require(Groups.Common.TextKeys)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function GroupsListHeader(props)
	local groupsWrapperContext = useGroupsWrapperContext()
	local navigation = useNavigation()

	local localization = useLocalization({
		title = TextKeys.HeadingGroups,
		seeAll = TextKeys.ActionSeeAll,
	})

	local callback = React.useCallback(function()
		if FFlagEnableGroupOverviewPane and groupsWrapperContext.navigateTo.previousView then
			groupsWrapperContext.navigateTo.previousView()
			return
		end

		navigation.goBack()
	end, { if FFlagEnableGroupOverviewPane then groupsWrapperContext.navigateTo.previousView else nil, navigation })

	local backButton = React.useMemo(function()
		return AppHeaderBar.makeBackButton(callback)
	end, { callback })

	local backButton2 = React.useMemo(function()
		local button = backButton()
		return React.createElement(
			View,
			{ tag = "align-x-left size-0 auto-xy", LayoutOrder = 1 },
			{ button = button }
		)
	end, { backButton })

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		LeftSection = React.createElement(
			View,
			{ tag = "row align-y-center gap-small auto-xy" },
			{
				BackButton = backButton2,
				Title = React.createElement(Text, {
					Text = localization.title,
					tag = "text-heading-medium text-align-x-left content-default",
					LayoutOrder = 2,
				}),
			}
		),
		SeeAllButton = React.createElement(Button, {
			testId = FFlagLuaAppAddTestIdsForArrow and "--communities-list-button-see-all" or nil,
			text = localization.seeAll,
			variant = ButtonVariant.Text,
			size = InputSize.Medium,
			onActivated = groupsWrapperContext.navigateTo.seeAllGroups,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
		}),
	})
end

return GroupsListHeader