local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AppBlox = require(parent.AppBlox)
local AppPage = require(parent.RobloxAppEnums).AppPage
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local FFlagSduiPageEntryUseSharedHooks = require(parent.SharedFlags).FFlagSduiPageEntryUseSharedHooks
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local getSidebarEntryIdentifier = require(Groups.Common.getSidebarEntryIdentifier)
local GroupOverviewPane = require(Groups.Components.GroupOverviewPane)
local GroupPageFrame = if FFlagEnableGroupHeader then require(Groups.Components.GroupPageFrame) else nil
local constants = require(Groups.Common.constants)
local GroupSidebarSkeleton = require(script.Parent.GroupSidebarSkeleton)
local GroupSidebarHeaderBar = require(script.Parent.GroupSidebarHeaderBar)

local function sidebarEntry(props, signalState: string?, loadingSlot)
	return React.createElement(SduiSharedUtilities.SduiPageEntryPoint, {
		appPage = AppPage.Groups,
		routeName = props.routeName,
		configKey = props.configKey,
		identifier = if signalState == nil or FFlagSduiPageEntryUseSharedHooks
			then signalState
			else `{props.configKey}_{signalState}`,
		pageTimer = props.pageTimer,
		includeNavigationHeaderBar = false,
		refresh = props.refresh,
		disableRootPadding = true,
		loadingSlot = loadingSlot,
	})
end

local function communityPage(props, groupId: string)
	local children = {
		[groupId] = React.createElement(GroupPageFrame, {
			groupId = groupId,
			locationTab = constants.OVERVIEW_LOCATION_TAB,
			enterFrom = props.enterFrom,
		}, {
			Content = React.createElement(GroupOverviewPane, {
				groupId = groupId,
				source = "communitySidebar",
			}),
		}),
	}
	return React.createElement(React.Fragment, nil, children)
end

local function GroupSidebarPageView(props)
	local tokens = Foundation.Hooks.useTokens()
	local showOverview = props.showOverview
	local selectedId = props.selectedId
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getSidebarEntryIdentifier(props.configKey, p)
		end)
	end, { props.configKey })
	local signalState = SignalsReact.useSignalState(computed)

	local sidebar = React.createElement(Foundation.View, {
		testId = "GroupSidebarPage.Sidebar",
		Size = if showOverview then UDim2.new(0, props.sidebarWidth, 1, 0) else UDim2.fromScale(1, 1),
		LayoutOrder = 1,
		tag = "col bg-surface-0",
	}, {
		Header = React.createElement(GroupSidebarHeaderBar, {
			title = props.title,
			createLabel = props.createLabel,
			canCreate = props.canCreate,
			onBack = props.onClose,
			onCreate = props.onCreate,
			isCompactTouch = props.isCompactTouch,
			LayoutOrder = 1,
		}),
		Content = React.createElement(
			Foundation.View,
			{ tag = "fill size-full-0", LayoutOrder = 2 },
			{
				Entry = sidebarEntry(props, signalState, React.createElement(GroupSidebarSkeleton)),
			}
		),
	})

	local overview
	if showOverview then
		overview = React.createElement(
			Foundation.View,
			{ LayoutOrder = 3, tag = "fill size-0-full clip", testId = "GroupSidebarPage.Overview" },
			{
				Content = if selectedId and selectedId ~= ""
					then (if FFlagEnableGroupHeader then communityPage(props, selectedId) else React.createElement(GroupOverviewPane, {
						groupId = selectedId,
						source = "communitySidebar",
					}))
					else nil,
			}
		)
	end

	local content
	if showOverview then
		content = React.createElement(Foundation.View, { tag = "row size-full" }, {
			Sidebar = sidebar,
			Divider = React.createElement(Foundation.Divider, {
				orientation = Foundation.Enums.Orientation.Vertical,
				LayoutOrder = 2,
				testId = "GroupSidebarPage.Divider",
			}),
			Overview = overview,
		})
	else
		content = sidebar
	end

	return React.createElement(AppBlox.FullscreenPageWithSafeArea, {
		includeStatusBar = true,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
	}, {
		Layout = React.createElement(Foundation.View, {
			tag = "size-full",
			testId = "GroupSidebarPage",
		}, {
			Content = content,
		}),
	})
end

return React.memo(GroupSidebarPageView)