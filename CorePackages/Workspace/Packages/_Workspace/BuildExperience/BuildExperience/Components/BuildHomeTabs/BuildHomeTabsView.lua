local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local FFlagBuildExperienceFoundationTabs = require(BuildExperience.Flags.FFlagBuildExperienceFoundationTabs)
local FFlagBuildInspirationTab = require(BuildExperience.Flags.FFlagBuildInspirationTab)
local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local FFlagSubTabSizeSmall = require(parent.SharedFlags).FFlagSubTabSizeSmall

local BuildTabStrip = require(BuildExperience.Components.BuildTabStrip.BuildTabStrip)
local createBuildHomeTabStore = require(BuildExperience.Stores.GetBuildHomeTabStore.createBuildHomeTabStore)
local useBuildHomeTabsViewModel = require(script.Parent.useBuildHomeTabsViewModel)

local View = Foundation.View

local createNextOrder = ReactUtils.createNextOrder

local BUILD_HOME_TAB = createBuildHomeTabStore.BUILD_HOME_TAB

local function isPageShown(p: number, p2: number, flag: boolean): boolean -- 3 equivalent calls inferred from this helper
	return flag or math.abs(p - p2) < 1
end

local function renderInspirationPage(props, content)
	local inspiration = BUILD_HOME_TAB.Inspiration
	local entry = props.tabOrder[inspiration]
	return React.createElement(View, {
		Position = props.pageOffset:map(function(value: number)
			return UDim2.fromScale(entry - value, 0)
		end),
		tag = "size-full",
		testId = `BuildHomeTabs.{inspiration}Page`,
	}, {
		Content = React.createElement(View, {
			Visible = props.pageOffset:map(function(value: number)
				return isPageShown(entry, value, props.activeTab == inspiration) -- inferred equivalent call
			end),
			tag = "size-full",
			testId = `BuildHomeTabs.{inspiration}Content`,
		}, { Content = content }),
	})
end

local function BuildHomeTabsView(props)
	local tabOrder = props.tabOrder
	local pageOffset = props.pageOffset

	local nextOrder = createNextOrder()

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col fill size-full",
		testId = "BuildHomeTabs",
	}, {
		TabsLayout = if FFlagBuildUpdatedSearchUXForGA or props.showTabs
			then React.createElement(
				View,
				{
					LayoutOrder = nextOrder(),
					tag = "composition-layout-detail size-full-0 auto-y",
				},
				{
					TabsBody = React.createElement(
						View,
						{ tag = "composition-content-body col size-full-0 auto-y" },
						{
							Tabs = if FFlagBuildExperienceFoundationTabs
								then React.createElement(Foundation.Tabs, {
									activeTabId = props.activeTab,
									onActivated = props.onTabActivated,
									tabs = props.tabs,
									size = if FFlagSubTabSizeSmall
										then Foundation.Enums.InputSize.Small
										else Foundation.Enums.InputSize.Medium,
									fillBehavior = props.tabsFillBehavior,
									testId = "BuildHomeTabs.Tabs",
								})
								else React.createElement(BuildTabStrip, {
									activeTabId = props.activeTab,
									activeOffset = pageOffset,
									onActivated = props.onTabActivated,
									tabs = props.tabs,
									testId = "BuildHomeTabs.Tabs",
								}),
						}
					),
				}
			)
			else nil,

		Panes = React.createElement(View, {
			LayoutOrder = nextOrder(),
			tag = "fill size-full clip",
			testId = "BuildHomeTabs.Panes",
		}, {
			GamesPage = React.createElement(View, {
				Position = pageOffset:map(function(value: number)
					return UDim2.fromScale(tabOrder[BUILD_HOME_TAB.Games] - value, 0)
				end),
				tag = "size-full",
				testId = "BuildHomeTabs.GamesPage",
			}, {
				Content = React.createElement(
					View,
					{
						Visible = pageOffset:map(function(value: number)
							return isPageShown( -- inferred equivalent call
								tabOrder[BUILD_HOME_TAB.Games],
								value,
								props.activeTab == BUILD_HOME_TAB.Games
							)
						end),
						tag = "size-full",
						testId = "BuildHomeTabs.GamesContent",
					},
					{ Content = props.gamesContent }
				),
			}),

			PreviewsPage = React.createElement(View, {
				Position = pageOffset:map(function(value: number)
					return UDim2.fromScale(tabOrder[BUILD_HOME_TAB.Previews] - value, 0)
				end),
				tag = "size-full",
				testId = "BuildHomeTabs.PreviewsPage",
			}, {
				Content = React.createElement(
					View,
					{
						Visible = pageOffset:map(function(value: number)
							return isPageShown( -- inferred equivalent call
								tabOrder[BUILD_HOME_TAB.Previews],
								value,
								props.activeTab == BUILD_HOME_TAB.Previews
							)
						end),
						tag = "size-full",
						testId = "BuildHomeTabs.PreviewsContent",
					},
					{ Content = props.previewsContent }
				),
			}),

			InspirationPage = if FFlagBuildInspirationTab and props.inspirationContent and tabOrder[BUILD_HOME_TAB.Inspiration] ~= nil
				then renderInspirationPage(props, props.inspirationContent)
				else nil,
		}),
	})
end

return BuildHomeTabsView