local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local MomentSearchTileView = require(script.Parent.MomentSearchTileView)
local MomentSearchDesktopPopover = require(script.Parent.MomentSearchDesktopPopover)
local MomentSearchRecommendationsSwimlane = require(script.Parent.MomentSearchRecommendationsSwimlane)
local MomentSearchExperienceCaption = require(script.Parent.MomentSearchExperienceCaption)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentsFeedSurface = require(Moments.Components.MomentsFeedSurface)
local MomentsBackHeader = require(Moments.Components.MomentsBackHeader)
local MomentOverlayInsetContext = require(Moments.Components.Feed.Items.Moment.MomentOverlayInsetContext)
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)

local View = Foundation.View
local Text = Foundation.Text
local ScrollView = Foundation.ScrollView
local Enums = Foundation.Enums
local usePreferences = Foundation.Hooks.usePreferences

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack,
}
if not FFlagMomentsSearchInterface then
	eventMap[Enum.KeyCode.Escape] = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack
end
local function noop() end

local function MomentSearchView(props)
	local isPopover = props.presentation == "popover"
	local onCancel = props.onCancel or props.onBack
	local reducedMotion = usePreferences().reducedMotion
	local tokens = Foundation.Hooks.useTokens()
	local state, setState = React.useState(0)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if isPopover then 0 else 1)
	React.useEffect(function()
		if not isPopover then
			fn(ReactOtter.instant(1))
			return
		end
		if reducedMotion then
			fn(ReactOtter.instant(1))
		else
			fn(ReactOtter.spring(1, options))
		end
	end, { isPopover, reducedMotion, fn })

	local mapped = animatedBinding:map(function(xScale: number)
		return UDim2.new(xScale, (1 - xScale) * 400, 0, 0)
	end)

	local children = {}
	for layoutOrder, props2 in props.recommendations do
		children[props2.id] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(110, 194),
			tag = "col gap-small",
		}, {
			Tile = React.createElement(View, { LayoutOrder = 1, Size = UDim2.fromOffset(110, 154) }, {
				Content = React.createElement(MomentSearchTileView, props2),
			}),
			Title = React.createElement(MomentSearchExperienceCaption, {
				LayoutOrder = 2,
				title = props2.title,
				universeId = props2.universeId,
			}),
		})
	end
	local children2 = {
		Layout = React.createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(2, 2),
			CellSize = props.cellSize,
			FillDirectionMaxCells = props.columns,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	if props.status == "loading" and #props.results == 0 then
		for i = 1, 12 do
			children2[`loading-{i}`] = React.createElement(Foundation.Skeleton, {
				LayoutOrder = i,
				Size = props.cellSize,
			})
		end
	else
		for layoutOrder, result in props.results do
			local clone = table.clone(result)
			clone.LayoutOrder = layoutOrder
			children2[result.id] = React.createElement(MomentSearchTileView, clone)
		end
	end

	local isError = props.status == "error"
	local flag = props.status == "ready" and #props.results == 0 and not props.hasMore
	local more
	if FFlagMomentsSearchInterface and props.showLoadMore ~= nil then
		more = props.showLoadMore
	else
		more = props.hasMore
	end

	local showLanding = props.showLanding
	local paddingymedium = isPopover or FFlagMomentsSearchInterface
	local children3 = {}
	if showLanding and #props.recommendations == 0 then
		for i = 1, 5 do
			children3[`placeholder-{i}`] = React.createElement(View, {
				LayoutOrder = i,
				tag = "col gap-small",
				Size = UDim2.fromOffset(110, 194),
				testId = `--moments-search-recommended-placeholder-{i}`,
			}, {
				Tile = React.createElement(Foundation.Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(110, 154),
				}),
				Title = React.createElement(Foundation.Skeleton, {
					LayoutOrder = 2,
					Size = UDim2.fromOffset(110, 16),
				}),
			})
		end
	end
	local header
	if props.selectedSource ~= nil then
		header = React.createElement(MomentsBackHeader, { onBack = props.onCloseViewer })
	end

	local hasRecommendations = not FFlagMomentsSearchInterface and #props.recommendations > 0

	local children4 = {
		RecommendedTitle = if showLanding
			then React.createElement(View, {
				LayoutOrder = 1,
				tag = {
					["row align-y-center gap-small size-full-0 auto-y"] = true,
					["padding-y-medium"] = paddingymedium,
					["padding-medium"] = not paddingymedium,
				},
				onActivated = if hasRecommendations then props.onOpenRecommendations else nil,
				testId = "--moments-search-recommended",
			}, {
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.labels.recommended,
					tag = "auto-xy text-heading-small content-emphasis",
				}),
				Chevron = if hasRecommendations
					then React.createElement(Foundation.Icon, {
						LayoutOrder = 2,
						name = BuilderIcons.Icon.ChevronSmallRight,
						size = Enums.IconSize.Small,
					})
					else nil,
			})
			else nil,

		RecommendedTitleGap = if FFlagMomentsSearchInterface and isPopover and showLanding
			then React.createElement(View, {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_50),
				testId = "--moments-search-recommended-title-gap",
			})
			else nil,

		Recommendations = if showLanding
			then React.createElement(MomentSearchRecommendationsSwimlane, {
				LayoutOrder = 3,
				gap = props.gap,
			}, if #props.recommendations > 0 then children else children3)
			else nil,

		Grid = if props.status ~= "idle"
			then React.createElement(
				View,
				{ LayoutOrder = 3, tag = "size-full-0 auto-y", testId = "--moments-search-results" },
				children2
			)
			else nil,

		Message = if isError or flag
			then React.createElement(
				View,
				{ LayoutOrder = 4, tag = "col align-x-center gap-medium size-full-0 auto-y padding-xlarge" },
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = if isError then props.labels.error else props.labels.empty,
						tag = "size-full-0 auto-y text-title-medium text-wrap content-emphasis",
					}),
					Retry = if isError
						then React.createElement(Foundation.Button, {
							LayoutOrder = 2,
							text = props.labels.retry,
							onActivated = props.onRetry,
							testId = "--moments-search-retry",
						})
						else nil,
				}
			)
			else nil,

		More = if more and not isError
			then React.createElement(
				View,
				{
					LayoutOrder = 5,
					tag = "col align-x-center size-full-0 auto-y padding-xlarge",
					testId = "--moments-search-more-container",
				},
				{
					Button = React.createElement(Foundation.Button, {
						text = props.labels.more,
						isDisabled = props.status == "loading",
						onActivated = props.onMore,
						testId = "--moments-search-more",
					}),
				}
			)
			else nil,
	}

	local body
	if isPopover then
		body = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col size-full-0 auto-y", testId = "--moments-search-scroll" },
			children4
		)
	else
		body = React.createElement(ScrollView, {
			LayoutOrder = 2,
			tag = "fill size-full-0",
			scrollingFrameRef = props.scrollRef,
			onAbsoluteSizeChanged = props.onSizeChanged,
			onCanvasPositionChanged = props.onScrolled,

			onAbsoluteCanvasSizeChanged = props.onLayoutChanged,
			onAbsoluteWindowSizeChanged = props.onLayoutChanged,
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
			layout = { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder },
			testId = "--moments-search-scroll",
		}, children4)
	end

	local children5 = React.createElement(
		View,
		{
			tag = {
				["col size-full-0 auto-y"] = isPopover,
				["col size-full"] = not isPopover,
			},
			padding = props.padding,
			onAbsoluteSizeChanged = if isPopover
				then function(guiObject)
					setState(guiObject.AbsoluteSize.Y)
				end
				else nil,
			testId = "--moments-search-content",
		},
		{
			Header = React.createElement(View, {
				LayoutOrder = 1,

				tag = {
					["row align-y-center gap-small size-full-0 auto-y"] = true,
					["padding-y-medium"] = paddingymedium,
					["padding-medium"] = not paddingymedium,
				},
			}, {
				Back = if not isPopover
					then React.createElement(Foundation.IconButton, {
						LayoutOrder = 1,

						icon = if FFlagMomentsSearchInterface
							then BuilderIcons.Icon.ArrowLargeLeft
							else BuilderIcons.Icon.ChevronLargeLeft,
						onActivated = props.onBack,
						testId = "--moments-search-back",
					})
					else nil,

				InputGrow = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "fill size-0-0 auto-y" },
					{
						InputContainer = React.createElement(View, {
							AnchorPoint = if isPopover then Vector2.new(0.5, 0) else Vector2.new(0, 0),
							Position = if isPopover then UDim2.fromScale(0.5, 0) else UDim2.fromScale(0, 0),
							Size = if isPopover then mapped else UDim2.fromScale(1, 0),
							tag = "size-full-0 auto-y",
						}, {
							Input = React.createElement(Foundation.TextInput, {
								text = props.text,
								label = "",
								placeholder = props.labels.search,
								width = UDim.new(1, 0),
								size = Enums.InputSize.Medium,
								leadingIcon = BuilderIcons.Icon.MagnifyingGlass,
								hasClearButton = true,
								textBoxRef = props.inputRef,
								onChanged = props.onChanged,
								onReturnPressed = props.onSubmit,
								testId = "--moments-search-input",
							}),
						}),
					}
				),
				Cancel = if isPopover
					then React.createElement(Foundation.Button, {
						LayoutOrder = 3,
						text = props.labels.cancel,
						variant = Enums.ButtonVariant.Utility,
						size = Enums.InputSize.Medium,
						onActivated = onCancel,
						testId = "--moments-search-cancel",
					})
					else nil,
			}),

			Body = body,
		}
	)

	local search
	if isPopover then
		search = React.createElement(MomentSearchDesktopPopover, {
			onDismiss = onCancel,
			contentHeight = if props.showLanding then math.max(state, 296) else state,
			fillAvailable = false,
		}, children5)
	else
		search = children5
	end

	return React.createElement(FocusNavigationUtils.FocusRoot, {
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isFocusable = props.isFocusable,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = props.backEventHandlers,
	}, {
		Page = React.createElement(View, {
			tag = {
				["size-full"] = true,
				["bg-surface-0"] = not isPopover,
			},
			testId = "--moments-search",
		}, {
			InputSink = if not isPopover
				then React.createElement(View, {
					tag = "size-full",
					ZIndex = 1,
					onActivated = noop,
					stateLayer = { affordance = Enums.StateLayerAffordance.None },
				})
				else nil,

			Content = React.createElement(View, {
				tag = "size-full",
				Visible = props.selectedSource == nil,
				ZIndex = 2,
				testId = "--moments-search-page-content",
			}, { Search = search }),
			Viewer = if props.selectedSource ~= nil
				then React.createElement(View, { tag = "size-full bg-surface-0", ZIndex = 3 }, {
					Inset = React.createElement(
						MomentOverlayInsetContext.Context.Provider,
						{ value = props.bottomInset },
						{
							Feed = React.createElement(MomentsFeedSurface, {
								source = props.selectedSource,
								initialIndex = props.selectedIndex,
								active = props.playbackActive,
								playbackActive = props.playbackActive,
								header = header,
							}),
						}
					),
				})
				else nil,
		}),
	})
end

return MomentSearchView