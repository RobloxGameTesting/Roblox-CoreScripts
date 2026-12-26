local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local DsaIllegalContentReporting = require(parent.DsaIllegalContentReporting)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local GenericReportLink = DsaIllegalContentReporting.GenericReportLink
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local InputLabel = Foundation.InputLabel
local InputSize = Foundation.Enums.InputSize
local isShowGenericIllegalContentReportingLink = DsaIllegalContentReporting.isShowGenericIllegalContentReportingLink
local OptionSelectorGroup = Foundation.OptionSelectorGroup
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local TextArea = Foundation.TextArea
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local SideModalDropdownButton = require(GenericAbuseReporting.Common.SideModalDropdownButton)

local function DualDropdownReportV2(data)
	local tokens = useTokens()
	local isOpen, setIsOpen = React.useState(true)
	local state, setState = React.useState("None")
	local state2, setState2 = React.useState(data.preselected and data.preselected.problem or nil)
	local state3, setState3 = React.useState(data.preselected and data.preselected.surface or nil)
	local text, setText = React.useState("")

	local state4, setState4 = React.useState("None")

	local localization = useLocalization({
		problemHeading = "Feature.ReportAbuse.Label.WhatWasWrong",
		surfaceHeading = "Feature.ReportAbuse.Label.WhereDidItHappen",
		selectOnePrompt = "Feature.ReportAbuse.Label.PleaseSelectOne",
		commentHeading = "Feature.ReportAbuse.Label.TellUsWhatHappenedNoOptional",
		textAreaPlaceholder = "Feature.SettingsHub.Label.ReportComment",
		submitButton = "Feature.ReportAbuse.Label.Report",
		continueButton = "Feature.ReportAbuse.Action.Continue",
		titleIpInfringement = "Feature.ReportAbuse.Title.SelectInSceneContinueYourReport",
	})

	local onChanged = React.useCallback(function(p)
		setText(p)
	end, {})

	local onActivated = React.useCallback(function()
		setState("Problem")
	end, {})

	local onActivated2 = React.useCallback(function()
		setState("Surface")
	end, {})

	local callback = React.useCallback(function()
		setIsOpen(false)
		task.wait(0.3)
		data.onClose()
	end, { data.onClose })

	local callback2 = React.useCallback(function()
		setState("None")
	end, {})

	local onValueChanged = React.useCallback(function(p: string)
		if state == "Problem" then
			local result = Dash.find(data.problems, function(problem)
				return problem.value == p
			end)
			setState2(result)
		else
			local result = Dash.find(data.surfaces, function(surface)
				return surface.value == p
			end)
			setState3(result)
		end
		callback2()
	end, { state, data.problems, data.surfaces, callback2 })

	local v = state2 and state2.value == "ip infringement"

	local onActivated3 = React.useCallback(function()
		local value = if state2 ~= nil then state2.value else ""
		local value2 = if state3 ~= nil then state3.value else ""

		if value == "" and value2 == "" then
			setState4("Both")
			return
		elseif value == "" then
			setState4("Problem")
			return
		elseif value2 == "" and not v then
			setState4("Surface")
			return
		end
		setState4("None")
		callback()
		data.onSubmit(value, value2, text)
	end, { state2, state3, text, callback, data.onSubmit, v })

	return React.createElement(React.Fragment, nil, {
		MainSheet = React.createElement(Sheet.Root, {
			isOpen = isOpen,
			onClose = callback,
		}, {
			Header = React.createElement(
				Sheet.Header,
				{ hasCloseAffordance = false },
				React.createElement(
					View,
					{ tag = "size-full-0 auto-y row gap-medium align-y-center" },
					{
						Icon = React.createElement(IconButton, {
							variant = ButtonVariant.Utility,
							icon = IconName.X,
							onActivated = callback,
							LayoutOrder = 1,
						}),
						Title = React.createElement(Text, {
							Text = if v then localization.titleIpInfringement else data.title,
							RichText = true,
							tag = "auto-xy text-wrap text-heading-small text-align-x-left",
							LayoutOrder = 2,
						}),
					}
				)
			),
			Content = React.createElement(Sheet.Content, nil, {
				ProblemFrame = React.createElement(
					View,
					{ tag = "size-full-0 auto-y col gap-small", LayoutOrder = 1 },
					{
						ProblemHeading = React.createElement(InputLabel, {
							Text = localization.problemHeading,
							size = InputSize.Small,
							LayoutOrder = 1,
						}),
						ProblemDropdownButton = React.createElement(SideModalDropdownButton, {
							text = state2 and state2.label or localization.chooseOne,
							onActivated = onActivated,
							isDropdownError = state4 == "Problem" or state4 == "Both",
							layoutOrder = 2,
						}),
						ProblemSubtext = React.createElement(Text, {
							Text = (state4 == "Problem" or state4 == "Both") and localization.selectOnePrompt or "",
							RichText = true,
							textStyle = tokens.Color.System.Alert,
							tag = "auto-xy text-wrap text-align-x-left text-body-small",
							LayoutOrder = 3,
						}),
					}
				),
				ProblemSurface = if v
					then nil
					else React.createElement(
						View,
						{ tag = "size-full-0 auto-y col gap-small", LayoutOrder = 2 },
						{
							SurfaceHeading = React.createElement(InputLabel, {
								Text = localization.surfaceHeading,
								size = InputSize.Small,
								LayoutOrder = 1,
							}),
							SurfaceDropdownButton = React.createElement(SideModalDropdownButton, {
								text = state3 and state3.label or localization.chooseOne,
								onActivated = onActivated2,
								isDropdownError = state4 == "Surface" or state4 == "Both",
								layoutOrder = 2,
							}),
							SurfaceSubtext = React.createElement(Text, {
								Text = (state4 == "Surface" or state4 == "Both") and localization.selectOnePrompt or "",
								RichText = true,

								textStyle = tokens.Color.System.Alert,
								tag = "auto-xy text-wrap text-align-x-left text-body-small",
								LayoutOrder = 3,
							}),
						}
					),
				TextArea = if v
					then nil
					else React.createElement(TextArea, {
						label = localization.commentHeading,
						text = text,
						placeholder = localization.textAreaPlaceholder,
						isRequired = false,
						onChanged = onChanged,
						width = UDim.new(1, 0),
						LayoutOrder = 3,
					}),
			}),
			Actions = React.createElement(Sheet.Actions, nil, {
				ActionsFrame = React.createElement(
					View,
					{ tag = "size-full-0 auto-xy col gap-small" },
					{
						SubmitButton = React.createElement(Button, {
							text = if v then localization.continueButton else localization.submitButton,
							onActivated = onActivated3,
							variant = ButtonVariant.Emphasis,
							width = UDim.new(1, 0),
							LayoutOrder = 0,
						}),
						GenericReportLink = if isShowGenericIllegalContentReportingLink()
							then React.createElement(GenericReportLink, {})
							else nil,
					}
				),
			}),
		}),

		OptionSheet = React.createElement(Sheet.Root, {
			isOpen = state ~= "None",
			onClose = callback2,
		}, {
			Header = React.createElement(
				Sheet.Header,
				{ hasCloseAffordance = false },
				React.createElement(
					View,
					{ tag = "auto-xy row gap-medium align-y-center" },
					{
						Icon = React.createElement(IconButton, {
							variant = ButtonVariant.Utility,
							icon = IconName.ChevronLargeLeft,
							onActivated = callback2,
							LayoutOrder = 1,
						}),
						Title = React.createElement(Text, {
							Text = state == "Problem" and localization.problemHeading or localization.surfaceHeading,
							RichText = true,
							tag = "auto-xy text-align-x-left text-wrap text-heading-small text-align-x-left",
							LayoutOrder = 2,
						}),
					}
				)
			),
			Content = React.createElement(Sheet.Content, nil, {
				Padding = React.createElement(View, {
					tag = "padding-top-xxsmall",
					LayoutOrder = 1,
				}),
				OptionsList = React.createElement(
					OptionSelectorGroup.Root,
					{
						value = if state == "Problem" and state2 ~= nil
							then state2.value
							elseif state == "Surface" and state3 ~= nil
							then state3.value
							else "",

						onValueChanged = onValueChanged,
						LayoutOrder = 2,
					},
					Dash.map(
						data[state == "Problem" and "problems" or "surfaces"],
						function(props)
							return React.createElement(OptionSelectorGroup.Item, {
								key = props.value,
								value = props.value,
								label = props.label,
								description = props.description,
								size = InputSize.Small,
							})
						end
					)
				),
			}),
		}),
	})
end

return React.memo(DualDropdownReportV2)