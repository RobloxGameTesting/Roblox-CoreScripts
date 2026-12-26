local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local React = require(parent.React)

local SearchBarContainer = require(BuildExperience.Components.SearchBar.SearchBarContainer)
local SearchEmptyState = require(BuildExperience.Components.SearchEmptyState.SearchEmptyState)

local refreshScrollingFrame = LuaSocialLibrariesDeps.SocialLibraries.config({}).Components.RefreshScrollingFrame

local HeaderBar = Foundation.HeaderBar
local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function SearchPageView(props)
	local children
	if props.showEmptyState then
		children = {
			EmptyState = React.createElement(SearchEmptyState, { testId = "SearchPage.EmptyState" }),
		}
	else
		children = {
			Content = React.createElement(
				View,
				{ tag = "col size-full-0 auto-y", testId = "SearchPage.Content" },
				props.children
			),
		}
	end
	local contentBody = React.createElement(
		View,
		{
			tag = "composition-content-body col size-full-0 auto-y",
			testId = "SearchPage.ContentBody",
		},
		children
	)
	local children2 = {
		ContentLayout = React.createElement(
			View,
			{
				tag = "composition-layout-detail size-full-0 auto-y",
				testId = "SearchPage.ContentLayout",
			},
			{ ContentBody = contentBody }
		),
	}
	local contentBody2 = React.createElement(
		View,
		{
			tag = "composition-content-body row align-y-center gap-small size-full",
			testId = "SearchPage.SearchBarContentBody",
		},
		{
			Back = React.createElement(IconButton, {
				LayoutOrder = 1,
				icon = IconName.ChevronLargeLeft,
				isCircular = true,
				onActivated = props.onBack,
				size = InputSize.Large,
				testId = "SearchPage.Back",
				variant = ButtonVariant.Utility,
			}),
			Search = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "fill auto-y" },
				{
					SearchBar = React.createElement(SearchBarContainer, props.searchBarProps),
				}
			),
		}
	)
	local layout = React.createElement(
		View,
		{
			tag = "composition-layout-detail size-full",
			testId = "SearchPage.SearchBarLayout",
		},
		{ ContentBody = contentBody2 }
	)

	return React.createElement(
		View,
		{ tag = "col size-full", testId = "SearchPage" },
		{
			Header = React.createElement(
				HeaderBar.Root,
				{ LayoutOrder = 1, testId = "SearchPage.Header" },
				{
					Content = React.createElement(HeaderBar.Content, nil, { Layout = layout }),
				}
			),
			Results = React.createElement(refreshScrollingFrame, {
				createFooter = props.createFooter,
				onCanvasPositionChangedCallback = props.onCanvasPositionChangedCallback,
				onCanvasSizeChangedCallback = props.onCanvasSizeChangedCallback,
				ref = props.scrollingFrameRef,
				refresh = props.refresh,
				scrollingElementProps = props.scrollingElementProps,
				usesBuilderIcon = true,
			}, children2),
		}
	)
end

return SearchPageView