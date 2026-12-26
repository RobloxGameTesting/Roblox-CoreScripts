local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local React = require(parent.React)

local BuildEmptyState = require(BuildExperience.Components.BuildEmptyState.BuildEmptyState)
local ExperienceResultsLoadingSkeleton = require(BuildExperience.Components.MyCreationsTab.ExperienceResultsLoadingSkeleton)
local FFlagBuildExperienceUnreadDotPolish = require(BuildExperience.Flags.FFlagBuildExperienceUnreadDotPolish)
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)

local AttentionDotSlot = if FFlagBuildExperienceUnreadDotPolish
	then require(BuildExperience.Components.AttentionDotSlot.AttentionDotSlot)
	else nil

local List = Foundation.List
local StatusIndicator = Foundation.StatusIndicator
local View = Foundation.View
local refreshScrollingFrame = LuaSocialLibrariesDeps.SocialLibraries.config({}).Components.RefreshScrollingFrame

local DataStatus = DataHydration.DataStatus
local InputSize = Foundation.Enums.InputSize
local StatusIndicatorShape = Foundation.Enums.StatusIndicatorShape
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local function PreviewsTabView(props)
	local isReady = #props.rows == 0 and props.listStatus == DataStatus.Ready
	local children = {}
	if #props.rows > 0 then
		for layoutOrder, row in props.rows do
			local trailing
			if FFlagBuildExperienceUnreadService and row.hasUnseenAttention then
				trailing = if FFlagBuildExperienceUnreadDotPolish
					then React.createElement(AttentionDotSlot, {
						testId = `PreviewsTab.AttentionDot.{row.universeId}`,
					})
					else React.createElement(StatusIndicator, {
						variant = StatusIndicatorVariant.Emphasis,
						shape = StatusIndicatorShape.Circle,
						testId = `PreviewsTab.AttentionDot.{row.universeId}`,
					})
			end

			children[`U{row.universeId}`] = React.createElement(List.Item, {
				LayoutOrder = layoutOrder,
				leading = { iconName = row.gameIcon },
				title = row.title,
				description = row.description,
				trailing = trailing,
				testId = `PreviewsTab.PreviewRow.{row.universeId}`,
				onActivated = row.onActivated,
			})
		end
	elseif props.listStatus == DataStatus.NotReady then
		for i = 1, 2 do
			children[`Loading{i}`] = React.createElement(ExperienceResultsLoadingSkeleton, {
				LayoutOrder = i,
				index = i,
				testIdPrefix = "PreviewsTab",
			})
		end
	end

	if props.listStatus == DataStatus.Failed then
		children.Error = React.createElement(List.Item, {
			LayoutOrder = #props.rows + 1,
			title = props.loadError,
			testId = "PreviewsTab.LoadError",
		})
	end

	if props.failedLoadMore then
		children.LoadMoreError = React.createElement(List.Item, {
			LayoutOrder = #props.rows + 2,
			title = props.loadError,
			testId = "PreviewsTab.LoadMoreError",
			onActivated = props.retryLoadMore,
		})
	end

	local isLoadingMore = props.isLoadingMore
	local createFooter = React.useCallback(function()
		if not isLoadingMore then
			return nil
		end

		return React.createElement(ExperienceResultsLoadingSkeleton, {
			LayoutOrder = 1,
			index = 1,
			testIdPrefix = "PreviewsTab",
		})
	end, { isLoadingMore })

	local results = React.createElement(refreshScrollingFrame, {
		refresh = props.refresh,
		onCanvasPositionChangedCallback = props.loadMoreIfNeeded,
		onCanvasSizeChangedCallback = props.loadMoreIfNeeded,
		createFooter = createFooter,
		usesBuilderIcon = true,
		scrollingElementProps = {
			LayoutOrder = 1,
			ZIndex = 1,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(1, 0, 1, 1),
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			[React.Tag] = "fill",
		},
	}, {
		ContentLayout = React.createElement(
			View,
			{
				tag = "composition-layout-detail size-full-0 auto-y",
				testId = "PreviewsTab.ContentLayout",
			},
			{
				ContentBody = React.createElement(
					View,
					{ tag = "composition-content-body col size-full-0 auto-y" },
					if isReady then {
						EmptyContent = React.createElement(
							View,
							{ tag = "col size-full" },
							{
								EmptyState = React.createElement(
									View,
									{
										tag = "col align-x-center align-y-center fill size-full-0 padding-large",
										testId = "PreviewsTab.Empty",
									},
									{
										Content = React.createElement(BuildEmptyState, {
											message = props.emptyText,
										}),
									}
								),
							}
						),
					} else {
						List = React.createElement(List.Root, {
							hasDivider = false,
							isContained = {
								isContained = false,
								hasMargin = false,
							},
							size = InputSize.Large,
						}, children),
					}
				),
			}
		),
	})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col fill size-full",
	}, {
		Filter = props.filterHeader,
		Results = results,
	})
end

return PreviewsTabView