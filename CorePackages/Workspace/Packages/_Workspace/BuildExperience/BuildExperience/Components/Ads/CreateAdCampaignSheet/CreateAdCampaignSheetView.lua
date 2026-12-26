local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local InlineLayout = require(parent.InlineLayout)

local Alert = Foundation.Alert
local Button = Foundation.Button
local Chip = Foundation.Chip
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local OptionSelectorGroup = Foundation.OptionSelectorGroup
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View
local inlineLayout = InlineLayout.Components.InlineLayout
local LinkElement = InlineLayout.Components.InlineLayoutElements.LinkElement
local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement

local CreateAdCampaignSheetConfig = require(script.Parent.CreateAdCampaignSheetConfig)
local FundedErrorDialogContainer = require(script.Parent.FundedErrorDialog.FundedErrorDialogContainer)
local FFlagBuildAdsUiPolish = require(BuildExperience.Flags.FFlagBuildAdsUiPolish)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError

local AlertSeverity = Foundation.Enums.AlertSeverity
local AlertVariant = Foundation.Enums.AlertVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local OptionSelectorGroupSize = Foundation.Enums.OptionSelectorGroupSize
local useTokens = Foundation.Hooks.useTokens

local snapPoints = { 1 }
local v = { name = "u", attributes = {} }

local function createLegalTextElement(text: string, fontStyle, textStyle)
	return TextElement.new({
		Text = text,
		fontStyle = fontStyle,
		textStyle = textStyle,
	})
end

local function createLegalElements(text: string, fontStyle, textStyle, onActivated, onActivated2)
	local elements = {}
	local v2 = 1
	local list = {
		{
			startMarker = CreateAdCampaignSheetConfig.ADVERTISING_TERMS_START_MARKER,
			endMarker = CreateAdCampaignSheetConfig.ADVERTISING_TERMS_END_MARKER,
			onActivated = onActivated,
		},
		{
			startMarker = CreateAdCampaignSheetConfig.ADVERTISING_STANDARDS_START_MARKER,
			endMarker = CreateAdCampaignSheetConfig.ADVERTISING_STANDARDS_END_MARKER,
			onActivated = onActivated2,
		},
	}

	while v2 <= #text do
		local v3
		local minStart
		local foundFinish
		for _, item in list do
			local start, finish = string.find(text, item.startMarker, v2, true)
			if start ~= nil and (minStart == nil or start < minStart) then
				v3 = item
				minStart = start
				foundFinish = finish
			end
		end

		if v3 == nil or minStart == nil or foundFinish == nil then
			table.insert(elements, createLegalTextElement(string.sub(text, v2), fontStyle, textStyle))
			break
		elseif minStart > v2 then
			table.insert(
				elements,
				createLegalTextElement(string.sub(text, v2, minStart - 1), fontStyle, textStyle)
			)
		end

		local start, finish = string.find(text, v3.endMarker, foundFinish + 1, true)
		if start == nil or finish == nil then
			table.insert(elements, createLegalTextElement(string.sub(text, minStart), fontStyle, textStyle))
			break
		end

		local text2 = string.sub(text, foundFinish + 1, start - 1)
		local onActivated3 = v3.onActivated
		table.insert(
			elements,
			LinkElement.new({
				TextElement.new({
					Text = text2,
					EngineTags = { v },
					fontStyle = fontStyle,
					textStyle = textStyle,
				}),
			}, {
				onActivated = function()
					onActivated3(text2)
				end,
			})
		)

		v2 = finish + 1
	end

	return elements
end

local function AdCampaignLegalText(props)
	local tokens = useTokens()
	local bodyMedium = tokens.Typography.BodyMedium
	local legalElements = createLegalElements(
		props.text,
		bodyMedium,
		tokens.Color.Content.Default,
		props.onAdvertisingTerms,
		props.onAdvertisingStandards
	)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y",
	}, {
		Layout = React.createElement(inlineLayout, {
			Elements = legalElements,
			VerticalPadding = UDim.new(0, bodyMedium.FontSize * (bodyMedium.LineHeight - 1) / 2),
		}),
	})
end

local function createBenefitRows(benefits)
	local children = {}
	for layoutOrder, benefit in benefits do
		children[`Benefit{layoutOrder}`] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "row align-y-center gap-xxlarge size-full-0 auto-y padding-y-xsmall",
		}, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = benefit.icon,
				size = IconSize.Large,
				tag = "content-emphasis",
			}),
			Label = React.createElement(Text, {
				LayoutOrder = 2,
				Text = benefit.text,
				tag = "fill auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
			}),
		})
	end
	return children
end

local function CampaignPrice(props)
	local tokens = useTokens()

	if props.option.originalPriceText == nil then
		return React.createElement(View, {
			LayoutOrder = 1,
			testId = props.testId,
			tag = "row align-y-center gap-xxsmall auto-xy",
		}, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = Foundation.Enums.IconName.Robux,
				size = IconSize.Small,
				tag = "content-default",
				testId = `{props.testId}-robux-icon`,
			}),
			Amount = React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.option.priceText,
				tag = "auto-xy text-body-medium content-default",
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = 1,
		testId = props.testId,
		tag = "row align-y-center gap-small auto-xy",
	}, {
		OriginalPrice = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "auto-xy" },
			{
				Content = React.createElement(
					View,
					{ ZIndex = 1, tag = "row align-y-center gap-xxsmall auto-xy" },
					{
						Icon = React.createElement(Icon, {
							LayoutOrder = 1,
							name = Foundation.Enums.IconName.Robux,
							size = IconSize.Small,
							tag = "content-default",
							testId = `{props.testId}-robux-icon`,
						}),
						Amount = React.createElement(Text, {
							LayoutOrder = 2,
							Text = props.option.originalPriceText,
							tag = "auto-xy text-body-medium content-default",
						}),
					}
				),
				Strikethrough = React.createElement(View, {
					ZIndex = 2,
					tag = "position-center-left anchor-center-left",
					Size = UDim2.new(1, 0, 0, 1),
					backgroundStyle = tokens.Color.Content.Default,
					testId = `{props.testId}-strikethrough`,
				}),
			}
		),
		Free = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.option.priceText,
			tag = "auto-xy text-title-medium content-emphasis",
			testId = `{props.testId}-free`,
		}),
	})
end

local function CampaignOptionItem(props)
	local tokens = useTokens()
	local ref = React.useRef(nil)

	React.useImperativeHandle(props.optionRef, function()
		return ref.current
	end)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y",
	}, {
		Selector = React.createElement(OptionSelectorGroup.Item, {
			value = props.option.value,
			label = props.option.title,
			metadata = props.option.runDates,
			description = props.option.description,
			isDisabled = props.isInteractionDisabled,
			ref = ref,
		}),
		Price = React.createElement(View, {
			Position = UDim2.new(1, -tokens.Padding.XLarge, 0, tokens.Padding.XLarge),
			ZIndex = 2,
			tag = "anchor-top-right auto-xy",
		}, {
			Content = React.createElement(CampaignPrice, {
				option = props.option,
				testId = `{props.testId}-price`,
			}),
		}),
	})
end

local function CreateAdCampaignSheetView(props)
	local tokens = useTokens()
	local isTwoOptions = props.variant == "twoOptions"

	local selectedOption
	if FFlagBuildAdsFundedNotCreatedError and isTwoOptions and props.isOptionLocked then
		selectedOption = props.selectedOption
	end

	local yOffset = math.ceil(tokens.Typography.CaptionSmall.FontSize * tokens.Typography.CaptionSmall.LineHeight * 2)

	local yOffset2 = math.ceil(
		tokens.Typography.CaptionMedium.FontSize * tokens.Typography.CaptionMedium.LineHeight * 2
	)
	local text = isTwoOptions and "two-options-ad-campaign" or "create-ad-campaign"
	local sheet = React.createElement(Sheet.Root, {
		isOpen = props.isOpen,
		ref = if isTwoOptions then props.sheetRootRef else nil,
		preferCenterSheet = true,
		snapPoints = snapPoints,
		onClose = props.onClose,
		testId = isTwoOptions and "TwoOptionsAdCampaignSheet" or nil,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = false },
			{
				HeaderRow = React.createElement(View, {
					LayoutOrder = 1,
					tag = {
						["row align-y-center size-full-0 auto-y"] = true,
						["flex-between"] = not isTwoOptions or props.showCloseButton,
						["align-x-right"] = isTwoOptions and not props.showCloseButton,
					},
				}, {
					Close = if not isTwoOptions or props.showCloseButton
						then React.createElement(IconButton, {
							LayoutOrder = 1,
							icon = Foundation.Enums.IconName.X,
							size = InputSize.Large,
							variant = ButtonVariant.Utility,
							isDisabled = props.isCreatePending,
							onActivated = props.onClose,
							testId = if isTwoOptions then `{text}-close` else nil,
						})
						else nil,

					Balance = if FFlagBuildAdsUiPolish
						then React.createElement(Chip, {
							LayoutOrder = 2,
							text = props.balanceText,
							leading = Foundation.Enums.IconName.Robux,
							variant = ChipVariant.Standard,
							size = ChipSize.Medium,
							onActivated = if isTwoOptions then props.onOpenBuyRobux else function() end,
							isDisabled = not isTwoOptions or props.isCreatePending,
							testId = isTwoOptions and "two-options-ad-campaign-balance" or nil,
						})
						else React.createElement(View, {
							LayoutOrder = 2,
							onActivated =
								if isTwoOptions and not props.isCreatePending then props.onOpenBuyRobux else nil,
							tag = "row align-y-center gap-small auto-xy padding-right-small",

							testId = isTwoOptions and "two-options-ad-campaign-balance" or nil,
						}, {
							Icon = React.createElement(Icon, {
								LayoutOrder = 1,
								name = Foundation.Enums.IconName.Robux,
								size = IconSize.Medium,
								tag = {
									["content-emphasis"] = props.balanceState == "ready",
									["content-muted"] = props.balanceState ~= "ready",
								},
							}),
							Amount = React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.balanceText,
								tag = {
									["auto-xy text-label-medium"] = true,
									["content-emphasis"] = props.balanceState == "ready",
									["content-muted"] = props.balanceState ~= "ready",
								},
							}),
						}),
				}),
			}
		),
		Content = React.createElement(Sheet.Content, nil, {
			Body = React.createElement(View, {
				tag = {
					["col size-full-0 auto-y"] = true,
					["gap-large"] = not isTwoOptions,
					["gap-xlarge"] = isTwoOptions,
				},
			}, {
				Introduction = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "col gap-xxsmall size-full-0 auto-y" },
					{
						Title = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.title,
							tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left content-emphasis",
						}),
						Description = React.createElement(Text, {
							LayoutOrder = 2,
							Text = props.description,
							tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-emphasis",
						}),
					}
				),
				Campaign = if isTwoOptions
					then React.createElement(
						View,
						{ LayoutOrder = 2, tag = "col gap-medium size-full-0 auto-y" },
						{
							Title = React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.startCampaignTitle,
								tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
							}),
							Options = React.createElement(OptionSelectorGroup.Root, {
								LayoutOrder = 2,
								value = props.selectedOption,
								onValueChanged = props.onOptionChanged,
								size = OptionSelectorGroupSize.Medium,
								Selectable = not props.isCreatePending,
								testId = "two-options-ad-campaign-options",
							}, {
								Feedback = if props.feedbackOption ~= nil
									then React.createElement(CampaignOptionItem, {
										LayoutOrder = 1,
										option = props.feedbackOption,
										optionRef = if props.selectedOption == props.feedbackOption.value
											then props.defaultOptionRef
											else nil,

										isInteractionDisabled = props.isCreatePending
											or selectedOption ~= nil and selectedOption ~= props.feedbackOption.value,
										testId = "two-options-ad-campaign-feedback-option",
									})
									else nil,

								Plays = if props.playsOption ~= nil
									then React.createElement(CampaignOptionItem, {
										LayoutOrder = 2,
										option = props.playsOption,
										optionRef = if props.selectedOption == props.playsOption.value
											then props.defaultOptionRef
											else nil,

										isInteractionDisabled = props.isCreatePending
											or selectedOption ~= nil and selectedOption ~= props.playsOption.value,
										testId = "two-options-ad-campaign-plays-option",
									})
									else nil,
							}),
						}
					)
					else React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "row align-y-center gap-small size-full-0 auto-y padding-medium stroke-standard stroke-default radius-medium bg-surface-0",
						},
						{
							Name = React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.campaignTitle,
								tag = "fill auto-y text-label-large text-wrap text-align-x-left content-emphasis",
							}),
							Price = React.createElement(
								View,
								{ LayoutOrder = 2, tag = "row align-y-center gap-small auto-xy" },
								{
									Estimated = React.createElement(
										View,
										{ LayoutOrder = 1, tag = "auto-xy" },
										{
											Content = React.createElement(
												View,
												{ ZIndex = 1, tag = "row align-y-center gap-xxsmall auto-xy" },
												{
													Icon = React.createElement(Icon, {
														LayoutOrder = 1,
														name = Foundation.Enums.IconName.Robux,
														size = IconSize.Small,
														tag = "content-default",
													}),
													Amount = React.createElement(Text, {
														LayoutOrder = 2,
														Text = props.estimatedPriceText,
														tag = "auto-xy text-body-large content-default",
													}),
												}
											),

											Strikethrough = React.createElement(View, {
												ZIndex = 2,
												tag = "position-center-left anchor-center-left",
												Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
												backgroundStyle = tokens.Color.Content.Default,
												testId = "create-ad-campaign-strikethrough",
											}),
										}
									),
									Free = React.createElement(Text, {
										LayoutOrder = 2,
										Text = props.freeText,
										tag = "auto-xy text-title-large content-emphasis",
									}),
								}
							),
						}
					),
				Disclaimer = if not isTwoOptions
					then React.createElement(Text, {
						LayoutOrder = 3,
						Text = props.earnedRobuxDisclaimer,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
					})
					else nil,

				Included = if not isTwoOptions
					then React.createElement(
						View,
						{
							LayoutOrder = 4,
							tag = "col gap-xxlarge size-full-0 auto-y padding-xlarge stroke-standard stroke-default radius-medium bg-surface-0",
						},
						{
							Title = React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.includedTitle,
								tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
							}),
							Benefits = React.createElement(
								View,
								{
									LayoutOrder = 2,
									tag = "col gap-xxlarge size-full-0 auto-y padding-bottom-small padding-left-medium",
								},
								createBenefitRows(props.benefits)
							),
						}
					)
					else nil,

				Legal = React.createElement(AdCampaignLegalText, {
					LayoutOrder = 5,
					text = props.legalText,
					onAdvertisingTerms = props.onAdvertisingTerms,
					onAdvertisingStandards = props.onAdvertisingStandards,
				}),
			}),
		}),
		Actions = React.createElement(Sheet.Actions, nil, {
			Footer = React.createElement(
				View,
				{ tag = "col gap-medium size-full-0 auto-y" },
				{
					Error = if props.hasCreateError and FFlagBuildAdsFundedNotCreatedError
						then React.createElement(Alert, {
							LayoutOrder = 0,
							variant = AlertVariant.Feedback,
							severity = AlertSeverity.Error,
							text = props.createErrorText,
							testId = `{text}-create-error`,
						})
						elseif props.hasCreateError then React.createElement(Text, {
							LayoutOrder = 0,
							Text = props.createErrorText,
							Size = if isTwoOptions then UDim2.new(1, 0, 0, yOffset2) else nil,
							tag = {
								["auto-y text-caption-medium text-wrap text-align-x-left text-align-y-bottom content-system-alert"] = isTwoOptions,
								["size-full-0 auto-y text-caption-medium text-wrap text-align-x-left content-system-alert"] = not isTwoOptions,
							},
							testId = `{text}-create-error`,
						})
						else nil,

					AdCredits = if isTwoOptions and props.showAdCreditsCallout
						then React.createElement(
							View,
							{
								LayoutOrder = 1,
								tag = "size-full-0 auto-y padding-bottom-small",
								testId = "two-options-ad-campaign-ad-credits",
							},
							{
								Link = React.createElement(View, {
									onActivated = props.onOpenAdsManager,
									tag = "row align-y-center size-full-0 auto-y padding-medium stroke-standard stroke-default radius-medium",
									testId = "two-options-ad-campaign-ad-credits-link",
								}, {
									Copy = React.createElement(
										View,
										{ LayoutOrder = 1, tag = "col fill gap-xxsmall auto-y" },
										{
											Title = React.createElement(Text, {
												LayoutOrder = 1,
												Text = props.adCreditsTitle,
												tag = "size-full-0 auto-y text-title-small text-wrap text-align-x-left content-emphasis",
											}),
											Description = React.createElement(Text, {
												LayoutOrder = 2,
												Text = props.adCreditsAction,
												tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
											}),
										}
									),
									ExternalLink = React.createElement(Icon, {
										LayoutOrder = 2,
										name = Foundation.Enums.IconName.ArrowUpRightFromSquare,
										size = IconSize.Small,
										tag = "auto-xy content-emphasis",
										testId = "two-options-ad-campaign-ad-credits-icon",
									}),
								}),
							}
						)
						else nil,

					Create = React.createElement(Button, {
						LayoutOrder = 2,
						text = props.createText,
						size = InputSize.Medium,
						variant = ButtonVariant.Emphasis,
						width = UDim.new(1, 0),
						isDisabled = if isTwoOptions then props.isCreateDisabled else nil,
						isLoading = props.isCreatePending or isTwoOptions and props.isFundingCheckPending,
						onActivated = props.onCreate,
						testId = `{text}-create-button`,
					}),
					Moderation = React.createElement(Text, {
						LayoutOrder = 3,
						Text = props.moderationNotice,
						Size = UDim2.new(1, 0, 0, yOffset),
						tag = "auto-y text-caption-small text-wrap text-align-x-left content-default",
						testId = `{text}-moderation-notice`,
					}),
				}
			),
		}),
	})

	if not FFlagBuildAdsFundedNotCreatedError then
		return sheet
	end

	return React.createElement(React.Fragment, nil, {
		Sheet = sheet,
		FundedErrorDialog = if isTwoOptions and props.fundedErrorDialog ~= nil
			then React.createElement(FundedErrorDialogContainer, props.fundedErrorDialog)
			else nil,
	})
end

return CreateAdCampaignSheetView