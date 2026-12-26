local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useNavigation = require(parent.Navigation).useNavigation
local useSocialTabsContext = require(SocialTabsPage.Contexts.useSocialTabsContext)
local FFlagSocialTabsPageSplitPaneLayout = require(parent.SharedFlags).FFlagSocialTabsPageSplitPaneLayout

local View = Foundation.View
local Text = Foundation.Text
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function SocialTabsHeader(props)
	local socialTabsContext = useSocialTabsContext()
	local navigation = useNavigation()

	local onActivated = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	return React.createElement(View, {
		tag = "row align-y-center gap-small size-full-0 auto-y padding-x-xlarge bg-surface-0",
		LayoutOrder = props.layoutOrder,
	}, {
		BackButton = if FFlagSocialTabsPageSplitPaneLayout and props.hideBackButton
			then React.createElement(View, {
				Size = UDim2.fromOffset(36, 36),
				LayoutOrder = 1,
			})
			else React.createElement(IconButton, {
				icon = IconName.ChevronLargeLeft,
				size = IconSize.Medium,
				variant = ButtonVariant.Utility,
				onActivated = onActivated,
				LayoutOrder = 1,
			}),
		Title = React.createElement(Text, {
			tag = "fill auto-y text-heading-medium text-align-x-left text-truncate-end content-emphasis",
			LayoutOrder = 2,
			Text = socialTabsContext.title or "",
		}),
	})
end

return SocialTabsHeader