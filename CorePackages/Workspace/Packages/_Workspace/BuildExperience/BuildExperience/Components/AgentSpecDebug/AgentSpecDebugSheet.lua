local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local FFlagBuildExperienceAdvancedPreviewSpecs = require(parent.SharedFlags).FFlagBuildExperienceAdvancedPreviewSpecs
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local Divider = Foundation.Divider
local Icon = Foundation.Icon
local Loading = Foundation.Loading
local RadioGroup = Foundation.RadioGroup
local Text = Foundation.Text
local TextInput = Foundation.TextInput
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local computed = Signals.createComputed(function()
	return "NotReady"
end)
local computed2 = Signals.createComputed(function()
	return nil
end)

local function getRows(signalState)
	local rows = {
		{ value = "default", title = "Default (latest)", description = nil, override = "", isPinned = false },
	}
	if signalState ~= nil then
		local rows2 = {}
		local rows3 = {}
		local set = {}
		for _, item in signalState.items do
			local isHash = item.pinned == CreatorAgentChat.PreviewSpecs.PreviewSpecPinned.Hash
			local text = if isHash then `pr-{item.prNumber}-hash` else `pr-{item.prNumber}`
			if not set[text] then
				set[text] = true
				table.insert(if item.pinned ~= nil then rows2 else rows3, {
					value = text,
					title = if item.title ~= "" then item.title else `PR #{item.prNumber}`,
					description = `#{item.prNumber} · {item.override}`,
					override = item.override,
					isPinned = item.pinned ~= nil,
				})
			end
		end
		for _, row in rows2 do
			table.insert(rows, row)
		end
		for i, row in rows3 do
			if i > 25 then
				break
			end
			table.insert(rows, row)
		end
	end
	return rows
end

local function getSelectedValue(rows, text: string, state: string?)
	if CreatorAgentChat.experimentOverride.normalize(text) == "" then
		return "default"
	end
	local value = ""

	for _, row in rows do
		if row.value ~= "default" and row.override == text and (value == "" or row.value == state) then
			value = row.value
		end
	end
	return value
end

local function AgentSpecDebugSheet(props)
	local tokens = Foundation.Hooks.useTokens()
	local text, setText = React.useState(props.specVersion or "")
	local hasSpecName = FFlagBuildExperienceAdvancedPreviewSpecs and props.specName ~= nil
	local state
	local setState
	if FFlagBuildExperienceAdvancedPreviewSpecs then
		state, setState = React.useState(props.specName or "build-on-mobile")
	end

	local state2, setState2 = React.useState(nil)

	React.useEffect(function()
		setState2(CreatorAgentChat.PreviewSpecs.getPreviewSpecsStore(false).refreshPreviewSpecs())
	end, {})
	local signalState = SignalsReact.useSignalState(if state2 ~= nil then state2.status else computed)
	local signalState2 = SignalsReact.useSignalState(if state2 ~= nil then state2.data else computed2)

	local rows = React.useMemo(function()
		return getRows(signalState2)
	end, { signalState2 })

	local state3, setState3 = React.useState(nil)
	local onValueChanged = React.useCallback(function(p: string)
		for _, row in rows do
			if row.value == p then
				setText(row.override)
				setState3(p)
				return
			end
		end
	end, { rows })

	local list

	if hasSpecName and state == "build-on-mobile-advanced" then
		list = React.createElement(Text, {
			Text = "Enter the published build-on-mobile-advanced preview hash below.",
			tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
		})
	elseif signalState == "Ready" then
		local yOffset = math.ceil(tokens.Typography.TitleMedium.FontSize * tokens.Typography.TitleMedium.LineHeight)
		local children = {}
		for layoutOrder, row in rows do
			children[row.value] = React.createElement(View, {
				LayoutOrder = layoutOrder,
				tag = "col size-full-0 auto-y",
			}, {
				Row = React.createElement(View, {
					LayoutOrder = 1,
					onActivated = function()
						onValueChanged(row.value)
					end,
					tag = "row align-y-center gap-medium size-full-0 auto-y padding-y-small",
				}, {
					Text = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "col fill gap-xsmall auto-y" },
						{
							TitleRow = React.createElement(
								View,
								{ LayoutOrder = 1, tag = "row align-y-top gap-xsmall size-full-0 auto-y" },
								{
									Title = React.createElement(Text, {
										LayoutOrder = 2,
										Text = row.title,
										tag = "auto-xy text-title-medium text-wrap text-align-x-left content-emphasis",
									}),
									Pin = if row.isPinned
										then React.createElement(View, {
											LayoutOrder = 1,
											Size = UDim2.fromOffset(0, yOffset),
											tag = "row align-y-center auto-x",
										}, {
											Icon = React.createElement(Icon, {
												name = IconName.Pin,
												size = IconSize.XSmall,
											}),
										})
										else nil,
								}
							),

							Description = if row.description
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = row.description,
									tag = "auto-xy text-body-medium text-wrap text-align-x-left",
								})
								else nil,
						}
					),

					Radio = React.createElement(RadioGroup.Item, {
						LayoutOrder = 2,
						label = "",
						size = InputSize.Medium,
						value = row.value,
					}),
				}),
				Divider = if layoutOrder < #rows then React.createElement(Divider, { LayoutOrder = 2 }) else nil,
			})
		end
		list = React.createElement(RadioGroup.Root, {
			onValueChanged = onValueChanged,
			Selectable = false,
			tag = "size-full-0 auto-y",
			value = getSelectedValue(rows, text, state3),
		}, {
			Rows = React.createElement(
				View,
				{ tag = "col size-full-0 auto-y" },
				children
			),
		})
	elseif signalState == "Failed" then
		list = React.createElement(Text, {
			Text = "Preview list unavailable",
			tag = "size-full-0 auto-y text-body-small text-align-x-left content-muted",
		})
	else
		list = React.createElement(
			View,
			{ tag = "row align-y-center gap-small size-full-0 auto-y" },
			{
				Spinner = React.createElement(Loading, {
					LayoutOrder = 1,
					size = IconSize.Small,
				}),
				Label = React.createElement(Text, {
					LayoutOrder = 2,
					Text = "Loading previews",
					tag = "auto-xy text-body-medium",
				}),
			}
		)
	end

	return React.createElement(Sheet.Root, {
		isOpen = true,
		preferCenterSheet = true,
		onClose = props.onClose,
		ref = props.focusRootRef,
		testId = props.testId,
	}, {
		Header = React.createElement(Sheet.Header, {
			hasCloseAffordance = props.hasCloseAffordance ~= false,
		}, {
			Title = React.createElement(Text, {
				Text = "Agent Spec",
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}),

		Content = React.createElement(Sheet.Content, nil, { List = list }),

		Actions = React.createElement(Sheet.Actions, nil, {
			Form = React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y" },
				{
					SpecName = if hasSpecName
						then React.createElement(RadioGroup.Root, {
							LayoutOrder = 0,
							value = state,
							testId = "AgentSpecDebug.SpecName",
							onValueChanged = function(kind: string)
								if kind == "build-on-mobile" or kind == "build-on-mobile-advanced" then
									setState(kind)
									setText("")
									setState3(nil)
								end
							end,
							tag = "size-full-0 auto-y",
						}, {
							Default = React.createElement(RadioGroup.Item, {
								LayoutOrder = 1,
								label = "Default spec",
								value = "build-on-mobile",
								testId = "AgentSpecDebug.SpecName.default",
							}),
							Advanced = React.createElement(RadioGroup.Item, {
								LayoutOrder = 2,
								label = "Advanced spec",
								value = "build-on-mobile-advanced",
								testId = "AgentSpecDebug.SpecName.advanced",
							}),
						})
						else nil,

					Input = React.createElement(TextInput, {
						LayoutOrder = 1,
						label = "specVersion",
						placeholder = "Leave empty for latest",
						text = text,
						width = UDim.new(1, 0),
						onChanged = setText,
					}),
					Save = React.createElement(Button, {
						LayoutOrder = 2,
						text = "Save",
						size = InputSize.Large,
						variant = Foundation.Enums.ButtonVariant.Emphasis,
						width = UDim.new(1, 0),
						onActivated = function()
							props.onSave(
								text,
								if hasSpecName and state == "build-on-mobile-advanced" then state else nil
							)
							props.onClose()
						end,
					}),
				}
			),
		}),
	})
end

return AgentSpecDebugSheet