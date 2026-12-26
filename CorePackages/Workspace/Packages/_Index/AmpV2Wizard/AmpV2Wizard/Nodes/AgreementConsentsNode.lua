local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local Checkbox = Foundation.Checkbox
local Divider = Foundation.Divider
local InputLabel = Foundation.InputLabel
local ScrollView = Foundation.ScrollView
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local InlineRichText = require(parent.InlineRichText)
local Renderer = InlineRichText.Renderer
local LinkBehavior = InlineRichText.Enums.LinkBehavior
local prepareRichTextCopy = InlineRichText.prepareRichTextCopy

local Types = require(AmpV2Wizard.Types)
local FullPageChrome = require(AmpV2Wizard.FullPageChrome)

local function renderRow(props, layoutOrder: number)
	return React.createElement(View, {
		tag = "row align-y-top gap-medium size-full-0 auto-y",
		LayoutOrder = layoutOrder,
	}, {
		Check = React.createElement(Checkbox, {
			label = "",
			isChecked = props.checked[layoutOrder] == true,
			onActivated = function()
				props.toggleRow(layoutOrder)
			end,
			size = InputSize.Medium,
			testId = `amp-v2-wizard-consent-row-{layoutOrder}`,
			LayoutOrder = 1,
		}),
		Label = React.createElement(Renderer, {
			text = props.labels[layoutOrder],
			textStyle = props.textStyle,
			fontStyle = props.fontStyle,
			linkerOptions = props.linkerOptions,
			wrapperProps = {
				tag = "fill size-full-0 auto-y",
				LayoutOrder = 2,
				selection = { Selectable = false },
				onActivated = function()
					props.toggleRow(layoutOrder)
				end,
			},
			nodeProps = {
				LINK = { showUnderline = true },
			},
		}),
	})
end

local function renderSection(props, text: string, isRequired: boolean, layoutOrder: number)
	local rows = {}
	for k, row in props.rows do
		if row.isRequired == isRequired then
			rows[`Row_{k}`] = renderRow(props, k)
		end
	end

	if next(rows) == nil then
		return nil
	end

	return React.createElement(View, {
		tag = "col gap-large size-full-0 auto-y",
		LayoutOrder = layoutOrder,
	}, {
		SectionLabel = React.createElement(InputLabel, {
			Text = text,
			LayoutOrder = 1,
		}),
		Rows = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y", LayoutOrder = 2 },
			rows
		),
	})
end

local function AgreementConsentsNode(props)
	local props2 = props.props
	local report = props.report
	local tokens = useTokens()

	local rows = props2.rows or {}

	local checked, setChecked = React.useState({})

	local count, count2, count3 = 0, 0, 0
	for k, row in rows do
		local flag = checked[k] == true
		if flag then
			count3 += 1
		end
		if row.isRequired then
			count += 1
			if flag then
				count2 += 1
			end
		end
	end

	local isChecked = #rows > 0 and count3 == #rows

	local onActivated = React.useCallback(function()
		local flag = not isChecked
		local dict = {}
		for k in rows do
			dict[k] = flag
		end
		setChecked(dict)
	end, { isChecked, rows })

	local toggleRow = React.useCallback(function(key: number)
		setChecked(function(dict)
			local clone = table.clone(dict)
			clone[key] = not dict[key]
			return clone
		end)
	end, {})

	local onActivated2 = React.useCallback(function()
		local acceptedRows = {}
		for k, row in rows do
			if checked[k] then
				table.insert(acceptedRows, { id = row.id, target = row.target })
			end
		end
		report("Agree", { acceptedRows = acceptedRows })
	end, { rows, checked, report })

	local callback = React.useCallback(function()
		report("Back")
	end, { report })

	local linkerOptions = React.useMemo(function()
		return {
			evaluateLinkBehavior = function()
				return LinkBehavior.Webview
			end,
		}
	end, {})

	local labels = React.useMemo(function()
		local result = {}

		for k, row in rows do
			result[k] = if type(row.label) == "string" then prepareRichTextCopy(row.label) else ""
		end
		return result
	end, { rows })

	local props3 = {
		rows = rows,
		labels = labels,
		checked = checked,
		toggleRow = toggleRow,
		linkerOptions = linkerOptions,
		textStyle = tokens.Color.Content.Emphasis,
		fontStyle = tokens.Typography.BodyMedium,
	}

	local hasBack = props.transitions ~= nil and props.transitions.Back ~= nil
	local content = React.createElement(View, { tag = "col size-full" }, {
		Body = React.createElement(ScrollView, {
			LayoutOrder = 1,
			flexItem = { FlexMode = Enum.UIFlexMode.Fill },
			Size = UDim2.fromScale(1, 0),
			scroll = {
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(0, 1),
			},
		}, {
			Content = React.createElement(
				View,
				{ tag = "col gap-xlarge size-full-0 auto-y padding-x-xlarge padding-y-xlarge" },
				{
					Intro = React.createElement(
						View,
						{ tag = "col gap-none size-full-0 auto-y", LayoutOrder = 1 },
						{
							Title = React.createElement(Text, {
								Text = props2.title,
								tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left text-align-y-top content-emphasis",
								LayoutOrder = 1,
							}),
							Description = React.createElement(Text, {
								Text = props2.description,
								tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left text-align-y-top content-default",
								LayoutOrder = 2,
							}),
						}
					),
					ConsentToAll = React.createElement(Checkbox, {
						label = props2.consentToAllLabel,
						isChecked = isChecked,
						onActivated = onActivated,
						size = InputSize.Medium,
						testId = "amp-v2-wizard-consent-all",
						LayoutOrder = 2,
					}),
					Separator = React.createElement(Divider, { LayoutOrder = 3 }),
					Required = renderSection(props3, props2.requiredSectionLabel, true, 4),
					Optional = renderSection(props3, props2.optionalSectionLabel, false, 5),
				}
			),
		}),
		Footer = React.createElement(
			View,
			{ tag = "col gap-small size-full-0 auto-y padding-x-xlarge padding-bottom-large", LayoutOrder = 2 },
			{
				Agree = React.createElement(Button, {
					text = props2.agreeLabel,
					onActivated = onActivated2,
					isDisabled = count2 ~= count,

					variant = ButtonVariant.Emphasis,
					size = InputSize.Medium,
					width = UDim.new(1, 0),
					LayoutOrder = 1,
				}),
			}
		),
	})

	return React.createElement(FullPageChrome, {
		title = props2.headerTitle,
		onBack = if hasBack then callback else nil,
	}, { Content = content })
end

return AgreementConsentsNode