local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local HeaderBar = Foundation.HeaderBar
local Icon = Foundation.Icon
local ScrollView = Foundation.ScrollView
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local MomentMediaTile = MomentsCommon.Media.MomentMediaTile

local reaction =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.Reaction) else MomentsCommon.Components.Reaction
local ReactionAssets = MomentsCommon.Components.ReactionAssets
local ReactionSize = MomentsCommon.Enums.ReactionSize
local FormFactor = MomentsCommon.Enums.FormFactor
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useFormFactor = MomentsCommon.Hooks.useFormFactor

local Constants = require(Moments.Constants)
local usePostInsightsPageViewModel = require(script.Parent.usePostInsightsPageViewModel)

local vector2 = Vector2.new(83, 124)

local vector2_2 = Vector2.new(94, 140)

local udim = UDim2.fromOffset(64, 24)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}
local frameProps = table.freeze({ ZIndex = Constants.DisplayOrder.Modals })

local function noop() end

local function Thumbnail(props)
	local tokens = useTokens()
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		cornerRadius = UDim.new(0, tokens.Radius.Small),
		Size = UDim2.fromOffset(props.size.X, props.size.Y),
		tag = "radius-small clip bg-surface-300",
		testId = "post-insights-thumbnail",
	}, {
		Media = if props.mediaItem ~= nil
			then React.createElement(MomentMediaTile, {
				mediaItem = props.mediaItem,
				isActive = false,
			})
			else nil,
	})
end

local function InteractionCounts(props)
	local tokens = useTokens()
	local children = {}
	for layoutOrder, interactionCount in props.interactionCounts do
		children[interactionCount.key] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			Size = if props.isWide then nil else UDim2.fromOffset(52, 0),
			tag = {
				["col align-x-center gap-xsmall padding-y-small"] = true,
				["auto-xy"] = props.isWide,
				["auto-y"] = not props.isWide,
			},
		}, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = interactionCount.icon,
				size = tokens.Size.Size_600,
				style = tokens.Color.Content.Emphasis,
			}),
			Count = React.createElement(Text, {
				LayoutOrder = 2,
				Text = interactionCount.countText,
				tag = "auto-xy text-label-small content-emphasis",
				testId = `post-insights-count-{interactionCount.key}`,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			row = true,

			["gap-xxlarge auto-xy"] = props.isWide,
			["align-x-center gap-small size-full-0 auto-y"] = not props.isWide,
		},
	}, children)
end

local function Summary(props)
	local viewProps = props.viewProps
	if not props.isWide then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "col align-x-center gap-xlarge size-full-0 auto-y",
		}, {
			Thumbnail = React.createElement(Thumbnail, {
				LayoutOrder = 1,
				mediaItem = viewProps.mediaItem,
				size = vector2,
			}),
			Counts = React.createElement(InteractionCounts, {
				LayoutOrder = 2,
				interactionCounts = viewProps.interactionCounts,
				isWide = false,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-y-center gap-xxlarge size-full-0 auto-y",
	}, {
		Thumbnail = React.createElement(Thumbnail, {
			LayoutOrder = 1,
			mediaItem = viewProps.mediaItem,
			size = vector2_2,
		}),
		Details = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col align-x-left fill gap-medium auto-y" },
			{
				Text = if viewProps.caption ~= nil or viewProps.postedOnText ~= nil
					then React.createElement(
						View,
						{
							LayoutOrder = 1,
							tag = "col align-x-left gap-xsmall size-full-0 auto-y",
							testId = "post-insights-summary-text",
						},
						{
							Caption = if viewProps.caption ~= nil
								then React.createElement(Text, {
									LayoutOrder = 1,
									Text = viewProps.caption,
									tag = "size-full-0 auto-y text-heading-small text-align-x-left text-truncate-end content-emphasis",
									testId = "post-insights-caption",
								})
								else nil,

							PostedOn = if viewProps.postedOnText ~= nil
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = viewProps.postedOnText,
									tag = "size-full-0 auto-y text-body-medium text-align-x-left content-default",
									testId = "post-insights-posted-on",
								})
								else nil,
						}
					)
					else nil,

				Counts = React.createElement(InteractionCounts, {
					LayoutOrder = 2,
					interactionCounts = viewProps.interactionCounts,
					isWide = true,
				}),
			}
		),
	})
end

local function SectionHeading(props)
	return React.createElement(Text, {
		LayoutOrder = props.LayoutOrder,
		Text = props.text,
		tag = "auto-xy text-heading-small content-emphasis",
	})
end

local function Metric(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = props.tag,
	}, {
		Label = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.label,
			tag = "auto-xy text-body-medium content-default",
			testId = `{props.testId}-label`,
		}),
		Value = if props.isLoading
			then React.createElement(Skeleton, {
				LayoutOrder = 2,
				Size = udim,
				testId = `{props.testId}-skeleton`,
			})
			else React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.valueText,
				tag = "auto-xy text-heading-small content-emphasis",
				testId = props.testId,
			}),
	})
end

local function ViewsChartSkeleton(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-small size-full-0 auto-y",
		testId = "post-insights-views-chart-skeleton",
	}, {
		Title = React.createElement(Skeleton, {
			LayoutOrder = 1,
			Size = UDim2.new(0.4, 0, 0, 22),
		}),
		Value = React.createElement(Skeleton, {
			LayoutOrder = 2,
			Size = UDim2.new(0.25, 0, 0, 32),
		}),
		Plot = React.createElement(Skeleton, {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, AnalyticsMetricChart.chartLayout.PLOT_HEIGHT),
		}),
	})
end

local function OverviewSection(props)
	local clone = table.clone(props.viewsChart)
	clone.layoutOrder = 2
	local children = {
		Heading = React.createElement(SectionHeading, { LayoutOrder = 1, text = props.heading }),
		ViewsChart = if props.isViewsChartLoading
			then React.createElement(ViewsChartSkeleton, { LayoutOrder = 2 })
			elseif props.isViewsChartVisible then React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col gap-large size-full-0 auto-y" },
				{
					TotalViews = React.createElement(Metric, {
						LayoutOrder = 1,
						label = props.totalViewsLabel,
						valueText = props.totalViewsText,
						isLoading = props.isTotalViewsLoading,
						tag = "col gap-xxsmall auto-xy",
						testId = "post-insights-total-views",
					}),
					Chart = React.createElement(AnalyticsMetricChart.MetricChart, clone),
				}
			)
			else nil,
	}

	local count = math.ceil(#props.overviewMetrics / 2)
	for i = 1, count do
		local children2 = {}
		for j = 1, 2 do
			local overviewMetric = props.overviewMetrics[(i - 1) * 2 + j]
			if overviewMetric ~= nil then
				children2[overviewMetric.key] = React.createElement(Metric, {
					LayoutOrder = j,
					label = overviewMetric.label,
					valueText = overviewMetric.valueText,
					isLoading = overviewMetric.isLoading,
					tag = "col fill gap-xxsmall auto-y padding-y-small",
					testId = `post-insights-metric-{overviewMetric.key}`,
				})
			end
		end
		children[`Row{i}`] = React.createElement(View, {
			LayoutOrder = i + 2,
			tag = "row gap-medium size-full-0 auto-y",
		}, children2)
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y padding-y-xsmall",
	}, children)
end

local function EngagementSection(props)
	local tokens = useTokens()

	local x
	if FFlagMomentsUseSharedReactions then
		x = tokens.Size.Size_600
	else
		x = assert(ReactionAssets.getSizePixels(ReactionSize.Small), "expected a pixel size for Small reactions")
	end
	local children = {}
	for layoutOrder, reactionCount in props.viewProps.reactionCounts do
		children[reactionCount.reactionType] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			sizeConstraint = { MinSize = Vector2.new(x, 0) },
			tag = "col align-x-center gap-xxsmall auto-xy",
			testId = `post-insights-reaction-item-{reactionCount.reactionType}`,
		}, {
			Reaction = React.createElement(reaction, {
				LayoutOrder = 1,
				reactionType = reactionCount.reactionType,
				size = ReactionSize.Small,
			}),
			Count = React.createElement(Text, {
				LayoutOrder = 2,
				Text = reactionCount.countText,
				tag = "auto-xy text-caption-medium content-emphasis",
				testId = `post-insights-reaction-{reactionCount.reactionType}`,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-large size-full-0 auto-y padding-y-xsmall",
	}, {
		Heading = React.createElement(SectionHeading, { LayoutOrder = 1, text = props.viewProps.engagementHeading }),
		Card = React.createElement(
			View,
			{
				LayoutOrder = 2,
				tag = "col gap-large size-full-0 auto-y padding-y-xsmall",
				testId = "post-insights-engagement-card",
			},
			{
				Total = React.createElement(Metric, {
					LayoutOrder = 1,
					label = props.viewProps.totalReactionsLabel,
					valueText = props.viewProps.totalReactionsText,
					tag = "col gap-xxsmall auto-xy",
					testId = "post-insights-total-reactions",
				}),
				Reactions = React.createElement(View, {
					LayoutOrder = 2,
					sizeConstraint = { MaxSize = Vector2.new(353, math.huge) },
					tag = "row flex-x-between size-full-0 auto-y",
				}, children),
			}
		),
	})
end

local function PostInsightsPageView(props)
	local deviceInsets = useDeviceInsets()
	local isWide = useFormFactor() == FormFactor.Wide

	local onBack = props.onBack
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onBack()
					object:cancel()
				end),
			},
		}
	end, { onBack })

	return React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
		frameProps = frameProps,
	}, {
		InputSink = React.createElement(View, {
			onActivated = noop,
			stateLayer = { affordance = StateLayerAffordance.None },
			tag = "size-full",
			ZIndex = 1,
		}),
		Page = React.createElement(
			View,
			{ tag = "col size-full bg-surface-0", testId = "post-insights-page", ZIndex = 2 },
			{
				Header = React.createElement(View, {
					LayoutOrder = 1,
					padding = {
						top = UDim.new(0, deviceInsets.top),
						left = UDim.new(0, deviceInsets.left),
						right = UDim.new(0, deviceInsets.right),
					},
					tag = "size-full-0 auto-y",
				}, {
					HeaderBar = React.createElement(
						HeaderBar.Root,
						{ hasBackground = false, testId = "post-insights-header" },
						{
							Leading = React.createElement(HeaderBar.Leading, nil, {
								Actions = React.createElement(HeaderBar.Actions, {
									actions = {
										{
											id = "back",
											icon = IconName.ChevronLargeLeft,
											onActivated = props.onBack,
										},
									},
								}),

								Title = React.createElement(Text, {
									LayoutOrder = 1,
									Text = props.title,
									tag = "auto-xy text-heading-medium text-truncate-end content-emphasis",
								}),
							}),
						}
					),
				}),
				Body = React.createElement(ScrollView, {
					LayoutOrder = 2,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(),
						ScrollingDirection = Enum.ScrollingDirection.Y,
					},
					tag = "fill size-full-0",
				}, {
					Centering = React.createElement(View, {
						padding = {
							bottom = UDim.new(0, deviceInsets.bottom),
							left = UDim.new(0, deviceInsets.left),
							right = UDim.new(0, deviceInsets.right),
						},
						tag = "col align-x-center size-full-0 auto-y",
					}, {
						Content = React.createElement(View, {
							sizeConstraint = { MaxSize = Vector2.new(608, math.huge) },
							tag = "col gap-xlarge size-full-0 auto-y padding-xlarge",
						}, {
							Summary = React.createElement(Summary, {
								LayoutOrder = 1,
								viewProps = props,
								isWide = isWide,
							}),
							Overview = React.createElement(OverviewSection, {
								LayoutOrder = 2,
								heading = props.overviewHeading,
								totalViewsLabel = props.totalViewsLabel,
								totalViewsText = props.totalViewsText,
								isTotalViewsLoading = props.isTotalViewsLoading,
								viewsChart = props.viewsChart,
								isViewsChartLoading = props.isViewsChartLoading,
								isViewsChartVisible = props.isViewsChartVisible,
								overviewMetrics = props.overviewMetrics,
							}),
							Engagement = React.createElement(EngagementSection, {
								LayoutOrder = 3,
								viewProps = props,
							}),
						}),
					}),
				}),
			}
		),
	})
end

return PostInsightsPageView