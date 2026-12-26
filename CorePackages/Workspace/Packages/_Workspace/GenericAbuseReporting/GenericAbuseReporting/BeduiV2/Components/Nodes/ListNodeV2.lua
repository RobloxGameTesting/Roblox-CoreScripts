local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local FocusBehaviors = require(parent.FocusBehaviors)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local Empty = Foundation.Empty
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local List = Foundation.List
local ListItemInputType = Foundation.Enums.ListItemInputType
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local Eyebrow = require(GenericAbuseReporting.BeduiV2.Components.Eyebrow)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local scrollToItem = require(GenericAbuseReporting.BeduiV2.Utils.scrollToItem)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation
local useListLoader = require(GenericAbuseReporting.BeduiV2.Loaders.useLoader).useListLoader

local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useLayoutSlots = LayoutSlots.useLayoutSlots

local FFlagAbuseReportInExpPlayerListV3 = require(parent.SharedFlags).FFlagAbuseReportInExpPlayerListV3
local FFlagAbuseReportListNodeFullBleed = require(GenericAbuseReporting.Flags.FFlagAbuseReportListNodeFullBleed)
local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local inputTypes = {
	chevron = nil,
	radio = ListItemInputType.Radio,
	toggle = ListItemInputType.Toggle,
	checkbox = ListItemInputType.Checkbox,
}

local function ListNodeLoading(props)
	local title = props.title
	local eyebrow = props.eyebrow
	local tokens = props.tokens
	return React.createElement(props.layout, {
		body = React.createElement(React.Fragment, nil, {
			Eyebrow = eyebrow and React.createElement(Eyebrow, {
				eyebrow = eyebrow,
				layoutOrder = 0,
			}),
			Title = React.createElement(props.titleSlot, {
				input = title,
				layoutOrder = 1,
			}),
			SkeletonContainer = React.createElement(
				View,
				{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 2 },
				{
					Skeleton1 = React.createElement(Skeleton, {
						radius = Radius.Medium,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					}),
					Skeleton2 = React.createElement(Skeleton, {
						radius = Radius.Medium,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					}),
					Skeleton3 = React.createElement(Skeleton, {
						radius = Radius.Medium,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					}),
					Skeleton4 = React.createElement(Skeleton, {
						radius = Radius.Medium,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					}),
					Skeleton5 = React.createElement(Skeleton, {
						radius = Radius.Medium,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					}),
				}
			),
		}),
	})
end

local function ListNodeError(props)
	local translateIntoString = useArTranslation().translateIntoString

	return React.createElement(props.layout, {
		body = React.createElement(React.Fragment, nil, {
			Eyebrow = props.eyebrow and React.createElement(Eyebrow, {
				eyebrow = props.eyebrow,
				layoutOrder = 0,
			}),
			Title = React.createElement(props.titleSlot, {
				input = props.title,
				layoutOrder = 1,
			}),
			ErrorText = React.createElement(TextWithTranslation, {
				input = translateIntoString(props.errorText),
				tag = "size-full-0 auto-y text-body-small",
				layoutOrder = 2,
			}),
			RetryButton = React.createElement(Button, {
				text = translateIntoString(props.retryButtonText),
				variant = ButtonVariant.Standard,
				fillBehavior = Foundation.Enums.FillBehavior.Fit,
				onActivated = props.retry,
				LayoutOrder = 3,
			}),
		}),
	})
end

local function ListNode(props)
	local tokens = useTokens()
	local state, setState = React.useState(props.initialValue or nil)
	React.useEffect(function()
		if props.selectionResetKey ~= nil then
			setState(props.initialValue)
		end
	end, { props.selectionResetKey, props.initialValue })
	local translateIntoString = useArTranslation().translateIntoString
	local sendEvent = useAbuseReportAnalytics().sendEvent
	local ref = React.useRef(nil)
	local has_scroll, set_has_scroll = React.useState(false)
	local did_scroll, set_did_scroll = React.useState(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)

	local listLoader = useListLoader(props.items)
	local loading = listLoader.loading
	local err = listLoader.error
	local retry = listLoader.retry
	local data = listLoader.data

	local layoutSlots = useLayoutSlots()
	local layout = layoutSlots.Layout
	local contentInset = layoutSlots.ContentInset

	local flag = data ~= nil and #data > 0
	local isContentFullBleed = FFlagAbuseReportListNodeFullBleed and flag

	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	local ref4 = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current
		if not current or not focusNavigation then
			return
		end
		if not data or #data == 0 then
			return
		end

		local mostRecentOrDefault = FocusBehaviors.mostRecentOrDefault(ref4.current)
		focusNavigation:registerFocusBehavior(current, mostRecentOrDefault)

		return function()
			focusNavigation:deregisterFocusBehavior(current, mostRecentOrDefault)
		end
	end, { focusNavigation, data, ref4 })

	React.useEffect(function()
		local current = ref.current
		if not current then
			return
		end

		local scrollingFrame = current:FindFirstChildWhichIsA("ScrollingFrame", true)
		if not scrollingFrame then
			return
		end

		local function checkScrollbar() -- 1 equivalent call inferred from this helper
			set_has_scroll(scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y)
		end

		local function onScroll()
			if scrollingFrame.CanvasPosition.Y > 0 then
				set_did_scroll(true)
			end
		end

		checkScrollbar() -- inferred equivalent call

		local absoluteCanvasSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize")
			:Connect(checkScrollbar)

		local absoluteWindowSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize")
			:Connect(checkScrollbar)
		local canvasPositionChangedConnection = scrollingFrame:GetPropertyChangedSignal("CanvasPosition")
			:Connect(onScroll)

		return function()
			absoluteCanvasSizeChangedConnection:Disconnect()
			absoluteWindowSizeChangedConnection:Disconnect()
			canvasPositionChangedConnection:Disconnect()
		end
	end, { loading })

	local ref5 = React.useRef({})
	local ref6 = React.useRef(nil)

	React.useEffect(function()
		if state then
			ref6.current = ref5.current[state]
			scrollToItem(ref, ref6)
		else
			ref6.current = nil
		end
	end, { state })

	React.useEffect(function()
		if err and not ref2.current then
			ref2.current = true
			sendEvent({
				sub_event_type = TelemetryEventType.Error,
				error_detail = if FFlagAbuseReportImproveErrorEvents
					then formatErrorDetailForAnalytics("list: async load failed", err)
					else { error_message = "list: async load failed: " .. err },
			})
		end
	end, { err, sendEvent })

	React.useEffect(function()
		if not loading and not err and (data == nil or #data == 0) and not ref3.current then
			ref3.current = true
			sendEvent({ sub_event_type = TelemetryEventType.EmptyState })
		end
	end, { loading, err, data, sendEvent })

	local variant = props.variant or "radio"
	local isChevron = variant == "chevron"

	local callback = React.useCallback(function(selected_index: number, selected_id: string)
		if not data then
			return
		end
		sendEvent({
			sub_event_type = TelemetryEventType.SelectItem,
			select_item_detail = {
				selected_index = selected_index,
				selected_id = selected_id,
				list_length = #data,
				has_scroll = has_scroll,
				did_scroll = did_scroll,
			},
		})
	end, { sendEvent, has_scroll, did_scroll, data })

	local callback2 = React.useCallback(function(id: string)
		if not data then
			return
		end

		setState(id)
		local v = 0
		Dash.forEach(data, function(p, p2)
			if p.id == id then
				v = p2
			end
		end)
		callback(v, id)
	end, { callback, data })

	local onActivated = React.useCallback(function()
		if not data then
			return
		end

		local result = Dash.find(data, function(p)
			return p.id == state
		end)
		if props.onNext then
			props.onNext(state, result)
		end
	end, { data, props.onNext, state })

	local title = layoutSlots.Title
	local hasListControls = props.listControls ~= nil

	if loading then
		return React.createElement(ListNodeLoading, {
			layout = layout,
			titleSlot = title,
			title = props.title,
			eyebrow = props.eyebrow,
			tokens = tokens,
		})
	end

	if err then
		return React.createElement(ListNodeError, {
			layout = layout,
			titleSlot = title,
			title = props.title,
			eyebrow = props.eyebrow,
			errorText = props.errorText,
			retryButtonText = props.retryButtonText,
			tokens = tokens,
			retry = retry,
		})
	end

	local createElement = React.createElement
	local fragment = React.Fragment
	local children

	if data == nil or #data == 0 then
		children = {
			Empty = React.createElement(Empty, {
				text = if props.emptyText then translateIntoString(props.emptyText) else nil,
			}),
		}
	else
		children = {
			Eyebrow = if FFlagAbuseReportListNodeFullBleed
				then nil
				else React.createElement(Eyebrow, {
					eyebrow = props.eyebrow,
					layoutOrder = 0,
				}),
			Title = if FFlagAbuseReportListNodeFullBleed
				then nil
				else React.createElement(title, {
					input = props.title,
					subtitle = props.subtitle,
					layoutOrder = 1,
				}),
			Header = if FFlagAbuseReportListNodeFullBleed
				then React.createElement(contentInset, { layoutOrder = 0 }, {
					Eyebrow = props.eyebrow and React.createElement(Eyebrow, {
						eyebrow = props.eyebrow,
						layoutOrder = 0,
					}),
					Title = React.createElement(title, {
						input = props.title,
						subtitle = props.subtitle,
						layoutOrder = 1,
					}),
					NodeHeader = if hasListControls
						then React.createElement(
							View,
							{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
							props.listControls
						)
						else nil,
				})
				else nil,

			NodeHeader = if hasListControls and not FFlagAbuseReportListNodeFullBleed
				then React.createElement(
					View,
					{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
					props.listControls
				)
				else nil,

			ItemListContainer = React.createElement(View, {
				tag = "size-full-0 auto-y",
				LayoutOrder = if hasListControls then 3 else 2,
			}, {
				ItemList = React.createElement(List.Root, {
					hasDivider = {
						hasDivider = true,
						isInset = false,
					},
					isContained = {
						isContained = false,
						hasMargin = true,
					},
				}, {
					Dash.map(data, function(props2, layoutOrder: number)
						local trailing
						if FFlagAbuseReportInExpPlayerListV3 and props.renderTrailingAccessory then
							trailing = props.renderTrailingAccessory(props2)
						end

						return React.createElement(List.Item, {
							leading =
								if type(props2.leading) == "string" then IconName[props2.leading] else props2.leading,
							title = translateIntoString(props2.label),
							description = if props2.description then translateIntoString(props2.description) else nil,
							trailing = trailing,
							onActivated = {
								onActivated = if isChevron
									then function()
										callback(layoutOrder, props2.id)
										if props.onNext then
											props.onNext(props2.id, props2)
										end
									end
									else function()
										callback2(props2.id)
									end,
								inputType = inputTypes[variant],
								isChecked = state == props2.id,
							},
							LayoutOrder = layoutOrder,
							ref = function(current)
								ref5.current[props2.id] = current
								if layoutOrder == 1 then
									ref4.current = current
								end
							end,
						})
					end),
				}),
			}),
			Footer = if FFlagAbuseReportListNodeFullBleed
				then props.footerItems and React.createElement(
					contentInset,
					{
						layoutOrder = if hasListControls then 4 else 3,
					},
					React.createElement(Footer, {
						footerItems = props.footerItems,
						additionalTag = "padding-top-medium",
					})
				)
				else props.footerItems and React.createElement(Footer, {
					footerItems = props.footerItems,
					additionalTag = "padding-top-medium",
					layoutOrder = if hasListControls then 4 else 3,
				}),
		}
	end

	local body = createElement(fragment, nil, children)

	local actions
	if props.onNext and not isChevron and state ~= nil then
		actions = React.createElement(Button, {
			text = translateIntoString(props.nextButtonText),
			variant = ButtonVariant.Emphasis,
			fillBehavior = FillBehavior.Fill,
			isLoading = props.isSubmitting,
			isDisabled = props.isSubmitting,
			onActivated = onActivated,
		})
	end

	return React.createElement(layout, {
		ref = ref,
		body = body,
		actions = actions,
		isContentFullBleed = isContentFullBleed,
	})
end

return React.memo(ListNode)