local parent = script:FindFirstAncestor("GamePlayButton").Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local PopForcePickerModel = require(script.Parent.PopForcePickerModel)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Popover = Foundation.Popover
local IconName = Foundation.Enums.IconName

local v = { Color3 = Color3.fromRGB(66, 49, 17), Transparency = 0 }
local v2 = { Color3 = Color3.fromRGB(255, 222, 128), Transparency = 0 }
local color = Color3.fromRGB(255, 205, 77)

local function PickerRow(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
		onActivated = props.onActivated,
		selection = { Selectable = true },
		backgroundStyle = if props.selected then v else props.tokens.Color.Surface.Surface_100,
		stroke = {
			Color = if props.selected then color else props.tokens.Color.Stroke.Default.Color3,
			Transparency = if props.selected then 0 else 1,
			Thickness = props.tokens.Stroke.Standard,
		},
		tag = "row align-y-center gap-small size-full-0 auto-y padding-small radius-small",
	}, {
		Choice = React.createElement(Icon, {
			LayoutOrder = 1,
			name = IconName.Check,
			size = props.tokens.Size.Size_400,
			style = if props.selected then v2 else { Transparency = 1 },
			testId = props.testId .. "-check",
		}),
		Location = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col fill gap-xxsmall size-0-0 auto-y" },
			{
				Name = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.name,
					textStyle = if props.selected then v2 else props.tokens.Color.Content.Emphasis,
					tag = "size-full-0 auto-y text-label-medium text-wrap",
				}),
				Detail = React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.detail,
					tag = "size-full-0 auto-y text-body-small text-wrap content-muted",
				}),
			}
		),
		Ping = if props.ping
			then React.createElement(Text, {
				LayoutOrder = 3,
				Text = props.ping,
				textStyle = props.pingStyle,
				tag = "auto-xy text-label-small",
			})
			else nil,
	})
end

local function PopForcePickerView(props)
	local tokens = props.tokens
	local flag = props.forcedPop ~= ""
	local displayCode = PopForcePickerModel.getDisplayCode(props.forcedPop)
	local children = {
		Auto = React.createElement(PickerRow, {
			LayoutOrder = 0,
			name = "Automatic matchmaking",
			detail = "Let Roblox choose a server",
			selected = not flag,
			tokens = tokens,
			testId = "pop-picker-auto",
			onActivated = function()
				props.onSelect("")
			end,
		}),
	}
	for layoutOrder, row in props.rows do
		local pingStyle
		if row.rttMs == nil then
			pingStyle = tokens.Color.Content.Muted
		elseif row.rttMs < 80 then
			pingStyle = tokens.Color.System.Success
		elseif row.rttMs < 160 then
			pingStyle = tokens.Color.System.Warning
		else
			pingStyle = tokens.Color.System.Alert
		end
		children[row.popCode] = React.createElement(PickerRow, {
			LayoutOrder = layoutOrder,
			name = PopForcePickerModel.getLocationName(row.popCode),
			detail = PopForcePickerModel.getDisplayCode(row.popCode),
			ping = PopForcePickerModel.formatPing(row.rttMs),
			pingStyle = pingStyle,
			selected = row.popCode == props.forcedPop,
			tokens = tokens,
			testId = "pop-picker-row-" .. row.popCode,
			onActivated = function()
				props.onSelect(row.popCode)
			end,
		})
	end

	return React.createElement(React.Fragment, nil, {
		Trigger = React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			testId = "pop-force-picker",
			ref = props.anchorRef,
			onActivated = props.onToggleMenu,
			selection = { Selectable = true },
			backgroundStyle = if flag then v else tokens.Color.Surface.Surface_200,
			stroke = {
				Color = if flag then color else tokens.Color.Stroke.Default.Color3,
				Transparency = if flag then 0 else tokens.Color.Stroke.Default.Transparency,
				Thickness = tokens.Stroke.Standard,
			},
			tag = "row align-y-center gap-xsmall auto-xy padding-small radius-small",
		}, {
			Label = React.createElement(Text, {
				LayoutOrder = 1,
				Text = if flag then displayCode else props.compact and "Auto" or "Server: Auto",
				textStyle = if flag then v2 else tokens.Color.Content.Emphasis,
				tag = "auto-xy text-label-small",
			}),
			Chevron = React.createElement(Icon, {
				LayoutOrder = 2,
				name = IconName.ChevronSmallDown,
				size = tokens.Size.Size_400,
				style = if flag then v2 else tokens.Color.Content.Emphasis,
			}),
		}),
		Menu = if props.isOpen
			then React.createElement(Popover.Root, { isOpen = true }, {
				Anchor = React.createElement(Popover.Anchor, { anchorRef = props.anchorRef }),
				Content = React.createElement(Popover.Content, {
					side = { position = Foundation.Enums.PopoverSide.Bottom, offset = tokens.Padding.Small },
					align = Foundation.Enums.PopoverAlign.End,
					hasArrow = false,
					onPressedOutside = props.onClose,
					backgroundStyle = tokens.Color.Surface.Surface_200,
					radius = Foundation.Enums.Radius.Medium,
					ref = props.focusRef,
				}, {
					MenuScroll = React.createElement(Foundation.ScrollView, {
						testId = "pop-picker-menu",
						Size = UDim2.fromOffset(props.menuSize.X, props.menuSize.Y),
						onAbsoluteCanvasSizeChanged = props.onCanvasSizeChanged,
						scroll = {
							CanvasSize = UDim2.fromOffset(0, 0),
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							ScrollingDirection = Enum.ScrollingDirection.Y,
						},
					}, {
						Panel = React.createElement(
							View,
							{ tag = "col gap-small size-full-0 auto-y padding-medium" },
							{
								Title = React.createElement(Text, {
									LayoutOrder = 1,
									Text = "Choose your server location",
									tag = "size-full-0 auto-y text-label-large text-wrap content-emphasis",
								}),
								Subtitle = React.createElement(Text, {
									LayoutOrder = 2,
									Text = "Server ping · lowest first",
									tag = "size-full-0 auto-y text-body-small text-wrap content-muted",
								}),
								Rows = React.createElement(View, {
									LayoutOrder = 3,
									tag = "col gap-small size-full-0 auto-y",
									padding = UDim.new(0, tokens.Stroke.Standard),
								}, children),
								More = if props.hasMore
									then React.createElement(Foundation.Button, {
										LayoutOrder = 4,
										text = props.showAll and "Show closest five" or "Show all locations",
										variant = Foundation.Enums.ButtonVariant.Utility,
										size = Foundation.Enums.InputSize.Small,
										onActivated = props.onToggleShowAll,
										testId = "pop-picker-show-all",
									})
									else nil,

								Empty = if #props.rows == 0
									then React.createElement(Text, {
										LayoutOrder = 5,
										Text = "No server ping samples yet. Reopen to refresh.",
										tag = "size-full-0 auto-y text-body-small text-wrap content-muted",
									})
									else nil,

								Error = if props.errorText
									then React.createElement(Text, {
										LayoutOrder = 6,
										Text = props.errorText,
										tag = "size-full-0 auto-y text-body-small text-wrap content-alert",
									})
									else nil,

								Hint = React.createElement(Text, {
									LayoutOrder = 7,
									Text = "Applies to all experiences until you choose Auto or restart Roblox.",
									tag = "size-full-0 auto-y text-body-small text-wrap content-muted",
								}),
							}
						),
					}),
				}),
			})
			else nil,
	})
end

return React.memo(PopForcePickerView)