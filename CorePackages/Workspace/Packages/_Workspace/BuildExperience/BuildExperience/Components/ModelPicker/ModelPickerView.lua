local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local FFlagBuildExperienceAdvancedPreviewSpecs = require(parent.SharedFlags).FFlagBuildExperienceAdvancedPreviewSpecs
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceModelPickerChipShrink = require(BuildExperience.Flags.FFlagBuildExperienceModelPickerChipShrink)

local AgentSpecDebugSheet = if FFlagBuildExperienceModelPicker
	then require(BuildExperience.Components.AgentSpecDebug.AgentSpecDebugSheet)
	else nil

local ModelPickerTypes = require(script.Parent.ModelPickerTypes)

local Chip = Foundation.Chip
local IconButton = Foundation.IconButton
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local function Option(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		isDisabled = props.isDisabled,
		selection = { Selectable = not props.isDisabled },
		cursor = Foundation.Enums.CursorType.RoundedRectNoInset,
		GroupTransparency = if props.isDisabled then 0.5 else 0,
		tag = {
			["col gap-xxsmall size-full-0 auto-y padding-medium stroke-standard radius-medium"] = true,
			["stroke-system-contrast"] = props.isSelected,
			["stroke-emphasis"] = not props.isSelected,
		},
		testId = props.testId,
	}, {
		Label = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.label,
			tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
		}),
		Description = if props.description
			then React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.description,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
			})
			else nil,
	})
end

local function ModelPickerView(props)
	local tokens = Foundation.Hooks.useTokens()
	local body
	local internalTesting = props.internalTesting
	local isSelected = internalTesting ~= nil and internalTesting.isSelected
	local previewHash = if internalTesting then internalTesting.previewHash else nil
	local contentemphasis = previewHash ~= nil and previewHash ~= ""
	if props.isOpen then
		local children = {}
		for layoutOrder, option in props.data.options do
			children[option.id] = React.createElement(Option, {
				LayoutOrder = layoutOrder,
				label = option.label,
				description = if option.isAvailable then option.description else props.unavailableText,
				isDisabled = props.isDisabled or not option.isAvailable,
				isSelected = not isSelected and props.selectedId == option.id,
				onActivated = function()
					props.onSelect(option.id)
				end,
				testId = `ModelPicker.Option.{option.id}`,
			})
		end
		body = React.createElement(
			View,
			{ tag = "col items-stretch gap-medium size-full-0 auto-y padding-y-xsmall", testId = "ModelPicker.Options" },
			{
				Options = React.createElement(React.Fragment, nil, children),
				Unavailable = if #props.data.options == 0
					then React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.unavailableText,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
					})
					else nil,

				InternalTesting = if internalTesting
					then React.createElement(Option, {
						LayoutOrder = #props.data.options + 2,
						label = internalTesting.label,
						description = internalTesting.description,
						isDisabled = props.isDisabled,
						isSelected = isSelected,
						onActivated = internalTesting.onSelect,
						testId = "ModelPicker.InternalTesting",
					})
					else nil,

				InternalSpec = if internalTesting and isSelected
					then React.createElement(View, {
						LayoutOrder = #props.data.options + 3,
						tag = "col gap-small size-full-0 auto-y",
					}, {
						Label = React.createElement(Text, {
							LayoutOrder = 1,
							Text = internalTesting.specLabel,
							fontStyle = tokens.Typography.TitleMedium,
							selection = { Selectable = false },
							stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
							tag = {
								["size-full-0 auto-y text-wrap text-align-x-left"] = true,
								["content-emphasis"] = not props.isDisabled,
								["content-muted"] = props.isDisabled,
							},
							testId = "ModelPicker.InternalSpec--label",
						}),
						Button = React.createElement(
							View,
							{
								LayoutOrder = 2,
								tag = "size-full-1000 stroke-standard stroke-emphasis radius-medium clip",
								testId = "ModelPicker.InternalSpec--container",
							},
							{
								Open = React.createElement(View, {
									ZIndex = 1,
									onActivated = internalTesting.onOpenSpec,
									isDisabled = props.isDisabled,
									selection = { Selectable = not props.isDisabled },
									cursor = Foundation.Enums.CursorType.RoundedRectNoInset,
									GroupTransparency = if props.isDisabled then 0.5 else 0,
									padding = {
										left = UDim.new(0, tokens.Padding.Small),
										right = UDim.new(0, tokens.Padding.Small + tokens.Size.Size_800),
									},
									tag = "size-full radius-medium",
									testId = "ModelPicker.InternalSpec",
								}, {
									Value = React.createElement(Text, {
										Text = if previewHash ~= nil and previewHash ~= ""
											then previewHash
											else internalTesting.placeholder,
										tag = {
											["size-full text-body-medium text-align-x-left text-truncate-end"] = true,
											["content-emphasis"] = contentemphasis,
											["content-muted"] = not contentemphasis,
										},
										testId = "ModelPicker.InternalSpec--value",
									}),
								}),
								Clear = React.createElement(IconButton, {
									ZIndex = 2,
									AnchorPoint = Vector2.new(1, 0.5),
									Position = UDim2.new(1, -tokens.Padding.Small, 0.5, 0),
									icon = Foundation.Enums.IconName.X,
									size = Foundation.Enums.InputSize.Small,
									variant = Foundation.Enums.ButtonVariant.Utility,
									isDisabled = props.isDisabled or not contentemphasis,
									onActivated = internalTesting.onClearSpec,
									testId = "ModelPicker.InternalSpec--clear",
								}),
							}
						),
						Hint = React.createElement(Text, {
							LayoutOrder = 3,
							Text = internalTesting.hint,
							tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
						}),
					})
					else nil,
			}
		)

		if #props.data.options == 0 and internalTesting == nil then
			body = React.createElement(Text, {
				Text = props.unavailableText,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
			})
		end
	end

	return React.createElement(React.Fragment, nil, {
		Chip = React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			sizeConstraint =
				if FFlagBuildExperienceModelPickerChipShrink then { MaxSize = Vector2.new(180, math.huge) } else nil,

			tag = {
				["auto-xy stroke-standard stroke-default radius-circle"] = true,
				shrink = FFlagBuildExperienceModelPickerChipShrink,
			},
		}, {
			Control = React.createElement(Chip, {
				text = props.label,
				trailing = Foundation.Enums.IconName.ChevronLargeDown,
				size = Foundation.Enums.ChipSize.Medium,
				variant = Foundation.Enums.ChipVariant.Utility,
				isDisabled = props.isDisabled,
				onActivated = props.onOpen,
				testId = "ModelPicker.Chip",
			}),
		}),
		AgentSpecSheet = if props.isSpecOpen and internalTesting
			then React.createElement(AgentSpecDebugSheet, {
				specVersion = internalTesting.previewHash,
				specName = if FFlagBuildExperienceAdvancedPreviewSpecs
					then internalTesting.previewSpecName or "build-on-mobile"
					else nil,

				onSave = internalTesting.onSaveSpec,
				onClose = props.onCloseSpec,
				focusRootRef = props.focusRootRef,
				hasCloseAffordance = props.hasCloseAffordance,
				testId = "ModelPicker.AgentSpecSheet",
			})
			else nil,

		Sheet = if props.isOpen
			then React.createElement(Sheet.Root, {
				isOpen = true,
				preferCenterSheet = true,
				onClose = props.onClose,
				ref = props.focusRootRef,
				testId = "ModelPicker.Sheet",
			}, {
				Header = React.createElement(Sheet.Header, {
					hasCloseAffordance = if props.hasCloseAffordance then nil else false,
				}, {
					Title = React.createElement(Text, {
						Text = props.title,
						tag = "shrink auto-xy text-heading-small text-wrap text-align-x-left content-emphasis",
					}),
				}),
				Content = React.createElement(Sheet.Content, nil, { Body = body }),
			})
			else nil,
	})
end

return ModelPickerView