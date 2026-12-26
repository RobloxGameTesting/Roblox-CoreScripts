local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local DialogSize = Foundation.Enums.DialogSize
local FillBehavior = Foundation.Enums.FillBehavior
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local List = Foundation.List
local ListItemInputType = Foundation.Enums.ListItemInputType
local Radius = Foundation.Enums.Radius
local Sheet = Foundation.Sheet
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local useInExpCustomSubmit = require(GenericAbuseReporting.BeduiV2.Hooks.useInExpCustomSubmit)
local useInExpFocusNavigationRefs = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useInExpFocusNavigationRefs)

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local Footer = require(GenericAbuseReporting.BeduiV2.Components.Footer)
local InExpDropdownWithPopover = require(GenericAbuseReporting.BeduiV2.Components.InExpDropdownWithPopover)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local scrollToItem = require(GenericAbuseReporting.BeduiV2.Utils.scrollToItem)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation
local useGroupedListLoader = require(GenericAbuseReporting.BeduiV2.Loaders.useLoader).useGroupedListLoader

local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useLayoutSlots = LayoutSlots.useLayoutSlots

local defineFastFlag = game:DefineFastFlag("FixChatSelectorDropdownPadding", false)

local function useScrollToSelected(state: string?, ref) -- 1 equivalent call inferred from this helper
	React.useEffect(function()
		if not state then
			return
		end

		local current = ref.current[state]
		if not current then
			return
		end

		local scrollingFrame = current:FindFirstAncestorWhichIsA("ScrollingFrame")
		if not scrollingFrame then
			return
		end

		local flag = false

		local v = { current = scrollingFrame.Parent }
		local v2 = { current = current }

		local function performScroll() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end
			scrollToItem(v, v2)
		end

		if current.AbsoluteSize.Y > 0 then
			performScroll() -- inferred equivalent call
		else
			local absoluteSizeChangedConnection
			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if current.AbsoluteSize.Y > 0 then
					absoluteSizeChangedConnection:Disconnect()
					performScroll() -- inferred equivalent call
				end
			end)

			task.delay(2, function()
				if absoluteSizeChangedConnection.Connected then
					absoluteSizeChangedConnection:Disconnect()
				end
			end)
		end

		return function()
			flag = true
		end
	end, { state })
end

local REPORT_MESSAGE_NOT_SHOWN_ITEM_ID = useInExpCustomSubmit.REPORT_MESSAGE_NOT_SHOWN_ITEM_ID

local function LoadingContent()
	local tokens = useTokens()

	return React.createElement(Sheet.Content, nil, {
		SkeletonContainer = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y" },
			Dash.map(table.create(5, true), function(_: boolean, key: number)
				return React.createElement(Skeleton, {
					key = tostring(key),
					radius = Radius.Medium,
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_800),
				})
			end)
		),
	})
end

local function ErrorContent(props)
	local translateIntoString = useArTranslation().translateIntoString

	return React.createElement(Sheet.Content, nil, {
		ErrorContainer = React.createElement(
			View,
			{ tag = "align-x-center align-y-center gap-medium size-full" },
			{
				ErrorText = React.createElement(Text, {
					Text = translateIntoString(props.errorText),
					RichText = true,
					tag = "auto-xy text-body-medium text-wrap text-align-x-left",
				}),
				RetryButton = React.createElement(Button, {
					text = translateIntoString(props.retryButtonText),
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fit,
					onActivated = props.retry or function() end,
				}),
			}
		),
	})
end

local function InExpChatSelectionNode(props)
	local state, setState = React.useState(props.initialValue or nil)
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(nil)
	local isOpen, setIsOpen = React.useState(true)
	local translateIntoString = useArTranslation().translateIntoString
	local ref2 = React.useRef({})
	local ref3 = React.useRef(false)
	local sendEvent = useAbuseReportAnalytics().sendEvent
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(false)

	local layoutSlots = useLayoutSlots()
	local layout = layoutSlots.Layout

	local groupedListLoader = useGroupedListLoader(props.items)
	local data = groupedListLoader.data or {}
	useScrollToSelected(state, ref2) -- inferred equivalent call

	React.useEffect(function()
		local current = ref6.current
		if not current then
			return
		end

		local scrollingFrame = current:FindFirstChildWhichIsA("ScrollingFrame", true)
		if not scrollingFrame then
			return
		end

		local function checkScrollbar() -- 1 equivalent call inferred from this helper
			ref4.current = scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y
		end

		local function onScroll()
			if scrollingFrame.CanvasPosition.Y > 0 then
				ref5.current = true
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
	end, { groupedListLoader.loading })

	React.useEffect(function()
		if groupedListLoader.error and not ref7.current then
			ref7.current = true
			sendEvent({
				sub_event_type = TelemetryEventType.Error,
				error_detail = if FFlagAbuseReportImproveErrorEvents
					then formatErrorDetailForAnalytics("inExpChatSelection: load failed", groupedListLoader.error)
					else { error_message = "inExpChatSelection: load failed: " .. groupedListLoader.error },
			})
		end
	end, { groupedListLoader.error, sendEvent })

	local flag = #data > 1
	local previous_channel_name = React.useMemo(function()
		if state2 then
			return state2
		end
		if state then
			for _, v in ipairs(data) do
				for _, item in ipairs(v.items) do
					if item.id == state then
						return v.id
					end
				end
			end
		end
		return data[1] and data[1].id or nil
	end, { state2, state, data })

	local result = React.useMemo(function()
		if #data == 0 then
			return {}
		end
		local result = Dash.find(data, function(p)
			return p.id == previous_channel_name
		end)

		local list
		if props.reportMessageNotShownText and props.reportMessageNotShownText ~= "" then
			list = {
				{
					id = REPORT_MESSAGE_NOT_SHOWN_ITEM_ID,
					label = props.reportMessageNotShownText,
				},
			}
		else
			list = {}
		end
		for _, v in ipairs(result and result.items or {}) do
			table.insert(list, v)
		end
		return list
	end, { data, previous_channel_name, props.reportMessageNotShownText })

	local id = result[#result] and result[#result].id or nil
	React.useEffect(function()
		if state then
			return
		end
		if not id then
			return
		end

		local current = ref2.current[id]
		if not current then
			return
		end

		local flag = false

		local function performScroll() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end
			scrollToItem(ref6, { current = current })
		end

		if current.AbsoluteSize.Y > 0 then
			performScroll() -- inferred equivalent call
		else
			local absoluteSizeChangedConnection
			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if current.AbsoluteSize.Y > 0 then
					absoluteSizeChangedConnection:Disconnect()
					performScroll() -- inferred equivalent call
				end
			end)

			task.delay(2, function()
				if absoluteSizeChangedConnection.Connected then
					absoluteSizeChangedConnection:Disconnect()
				end
			end)
		end

		return function()
			flag = true
		end
	end, { id, state })

	React.useEffect(function()
		if not groupedListLoader.loading and not groupedListLoader.error and #result == 0 and not ref8.current then
			ref8.current = true
			sendEvent({ sub_event_type = TelemetryEventType.EmptyState })
		end
	end, { groupedListLoader.loading, groupedListLoader.error, result, sendEvent })

	local onActivated = React.useCallback(function()
		ref3.current = true
		setIsOpen(false)
	end, {})

	local callback = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local state3, onOpenChange = React.useState(false)

	local ref9 = useInExpFocusNavigationRefs(
		FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		callback,
		not state3
	)

	local items = React.useMemo(function()
		return Dash.map(data, function(p)
			return { id = p.id, text = p.label }
		end)
	end, { data })

	local onActivated2 = React.useCallback(function()
		setState(REPORT_MESSAGE_NOT_SHOWN_ITEM_ID)
		ref.current = { id = REPORT_MESSAGE_NOT_SHOWN_ITEM_ID, label = props.reportMessageNotShownText }
		onActivated()
	end, { onActivated })

	local sheetContent = if groupedListLoader.loading
		then React.createElement(LoadingContent)
		elseif groupedListLoader.error
		then React.createElement(ErrorContent, {
			retry = groupedListLoader.retry,
			errorText = props.errorText,
			retryButtonText = props.retryButtonText,
		})
		elseif #result == 0
		then React.createElement(Sheet.Content, nil, {
			Empty = React.createElement(
				View,
				{ tag = "col align-x-center align-y-center gap-medium size-full" },
				{
					Empty = React.createElement(TextWithTranslation, {
						input = props.emptyText,
						tag = "auto-xy",
						LayoutOrder = 1,
					}),
					ReportAMessageNotShown = React.createElement(Text, {
						Text = `<u>{translateIntoString(props.reportMessageNotShownText)}</u>`,
						RichText = true,
						tag = "auto-xy padding-small text-wrap text-align-x-center radius-medium",
						onActivated = onActivated2,
						LayoutOrder = 2,
					}),
				}
			),
		})
		else React.createElement(Sheet.Content, {
			isContentFullBleed = true,
			ref = ref6,
		}, {
			ChannelDropdown = if defineFastFlag and flag then React.createElement(
					View,
					{
						tag = "auto-xy padding-x-xlarge padding-top-xsmall",
						LayoutOrder = 1,
					},
					React.createElement(InExpDropdownWithPopover, {
						value = previous_channel_name,
						items = items,
						LayoutOrder = 1,
						onOpenChange = onOpenChange,
						onItemChanged = function(p)
							local new_channel_name = tostring(p)
							setState(nil)
							setState2(new_channel_name)

							sendEvent({
								sub_event_type = TelemetryEventType.TextChannelSwitch,
								text_channel_switch_detail = {
									previous_channel_name = previous_channel_name or "",

									new_channel_name = new_channel_name,
									channel_count = #data,
								},
							})
						end,
					})
				)
				elseif flag then React.createElement(InExpDropdownWithPopover, {
					value = previous_channel_name,
					items = items,
					LayoutOrder = 1,
					onOpenChange = onOpenChange,
					onItemChanged = function(p)
						local new_channel_name = tostring(p)
						setState(nil)
						setState2(new_channel_name)

						sendEvent({
							sub_event_type = TelemetryEventType.TextChannelSwitch,
							text_channel_switch_detail = {
								previous_channel_name = previous_channel_name or "",

								new_channel_name = new_channel_name,
								channel_count = #data,
							},
						})
					end,
				})
				else nil,

			ItemList = React.createElement(
				List.Root,
				{
					hasDivider = {
						hasDivider = true,
						isInset = false,
					},
					isContained = { isContained = false, hasMargin = true },
					LayoutOrder = 2,
				},
				{
					Dash.map(result, function(props, index: number)
						local trailing
						if props.meta and props.meta.presetId and props.meta.presetId ~= "" then
							trailing = React.createElement(Icon, {
								name = IconName.LightningBolt,
								variant = IconVariant.Filled,
							})
						end
						return React.createElement(List.Item, {
							description = translateIntoString(props.label),
							trailing = trailing,
							onActivated = {
								onActivated = function()
									setState(props.id)
									ref.current = props
									sendEvent({
										sub_event_type = TelemetryEventType.SelectItem,
										select_item_detail = {
											selected_index = index,
											selected_id = props.id,
											list_length = #result,
											has_scroll = ref4.current,
											did_scroll = ref5.current,
										},
									})
								end,
								inputType = ListItemInputType.Radio,
								isChecked = state == props.id,
							},
							LayoutOrder = index,
							ref = function(p)
								ref2.current[props.id] = p
							end,
							key = props.id,
						})
					end),
				}
			),
			Footer = props.footerItems and React.createElement(Footer, {
				footerItems = props.footerItems,
				additionalTag = "padding-top-medium",
				layoutOrder = 3,
			}),
		})

	return React.createElement(React.Fragment, nil, {
		Content = React.createElement(layout, { body = nil, actions = nil }),
		ChatSelectionSheet = React.createElement(Sheet.Root, {
			ref = ref9,
			isOpen = isOpen,
			centerSheetHeight = 1,
			size = DialogSize.Medium,
			preferCenterSheet = true,
			snapPoints = { 0.9 },

			onClose = function()
				if ref3.current then
					ref3.current = false
					if props.onNext then
						props.onNext(state, ref.current)
					end
				elseif props.goBack then
					props.goBack()
				end
			end,
		}, {
			SheetHeader = React.createElement(Sheet.Header, nil, {
				Title = React.createElement(Text, {
					tag = "align-x-left auto-xy text-title-large text-truncate-end content-emphasis",
					Text = translateIntoString(props.title),
				}),
			}),
			SheetContent = sheetContent,
			SheetActions = if not groupedListLoader.loading and not groupedListLoader.error and state ~= nil and (state ~= REPORT_MESSAGE_NOT_SHOWN_ITEM_ID or #result > 0)
				then React.createElement(Sheet.Actions, nil, {
					Button = React.createElement(Button, {
						variant = ButtonVariant.Emphasis,
						text = translateIntoString(props.nextButtonText),
						isLoading = props.isSubmitting,
						isDisabled = props.isSubmitting,
						fillBehavior = FillBehavior.Fill,
						onActivated = onActivated,
					}),
				})
				else nil,
		}),
	})
end

return React.memo(InExpChatSelectionNode)