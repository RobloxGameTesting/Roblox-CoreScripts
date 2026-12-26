local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceDevProductRecovery = require(BuildExperience.Flags.FFlagBuildExperienceDevProductRecovery)

local FoundationCloudAssets
if FFlagBuildExperienceMonetizationNativeUI then
	FoundationCloudAssets = require(parent.FoundationCloudAssets)
end

local LocalizationRoactContext = Localization.LocalizationRoactContext
local useLocalization = Localization.Hooks.useLocalization

local AgentCard = require(script.Parent.AgentCard)
local devProductSummary = require(script.Parent.devProductSummary)
local summaryKeys = devProductSummary.summaryKeys
local createCardTitle = devProductSummary.createCardTitle
local summaryText = devProductSummary.summaryText
local AgentCardActions = require(script.Parent.AgentCardActions)
local ChatCardPriority = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(BuildExperience.Components.Chat.ChatCardEmphasis.useChatCardEmphasis)

local FFlagBuildExperienceMonetizationFailureCauses = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationFailureCauses)

local FFlagBuildExperienceMonetizationCardFixes = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationCardFixes)
local Button = Foundation.Button
local Image = Foundation.Image
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local assetId
if FFlagBuildExperienceMonetizationNativeUI then
	FoundationCloudAssets.preloadAsset("pictograms/robux")
	assetId = FoundationCloudAssets.Assets["pictograms/robux"].assetId
end

local function AgentDevProductCard(props)
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local localization = useLocalization({
		title = summaryKeys(props).title,
		approve = LocalizationStrings.AGENT_DEV_PRODUCT_APPROVE,
		reject = if FFlagBuildExperienceMonetizationNativeUI
			then LocalizationStrings.MONETIZATION_CANCEL
			else LocalizationStrings.AGENT_DEV_PRODUCT_REJECT,
		defaultName = LocalizationStrings.AGENT_DEV_PRODUCT_DEFAULT_NAME,
		unavailablePrice = LocalizationStrings.AGENT_DEV_PRODUCT_PRICE_UNAVAILABLE,
		preview =
			if FFlagBuildExperienceMonetizationNativeUI then LocalizationStrings.GAME_CONFIGURATION_PREVIEW else nil,

		create = if FFlagBuildExperienceMonetizationNativeUI
			then LocalizationStrings.MONETIZATION_EMPTY_CREATE_PRODUCT
			else nil,

		error =
			if FFlagBuildExperienceDevProductRecovery then LocalizationStrings.BUILD_ELIGIBILITY_ERROR_TITLE else nil,

		retry = if FFlagBuildExperienceDevProductRecovery then LocalizationStrings.MONETIZATION_RETRY else nil,
		imageInReview = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_IMAGE_IN_REVIEW
			else nil,

		imagePreparing = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_IMAGE_PREPARING
			else nil,

		imageTooLarge = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_IMAGE_TOO_LARGE
			else nil,

		imageTimedOut = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_IMAGE_TIMED_OUT
			else nil,

		imageFailed = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_IMAGE_FAILED
			else nil,

		moderated = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_MODERATION_ERROR
			else nil,

		noUniverse = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_NO_UNIVERSE
			else nil,

		rateLimited = if FFlagBuildExperienceMonetizationFailureCauses
			then LocalizationStrings.MONETIZATION_CAUSE_RATE_LIMITED
			else nil,
	})

	local testId = props.testId or "agent-dev-product-card"
	local isPending = FFlagBuildExperienceDevProductRecovery and props.isPending == true
	local canRetry = FFlagBuildExperienceDevProductRecovery and props.canRetry == true
	local isReadOnly = props.isReadOnly == true
	local isActionDisabled = props.isActionDisabled == true or isPending
	local isDisabled = isActionDisabled or isReadOnly
	local ref = if FFlagBuildExperienceDevProductRecovery then React.useRef(false) else nil
	local isCreate = FFlagBuildExperienceMonetizationNativeUI and props.action == "create"
	local chatCardEmphasis = useChatCardEmphasis(if isDisabled then nil else ChatCardPriority.AgentProposal)
	local state = false
	local setState
	local callback
	if FFlagBuildExperienceMonetizationNativeUI then
		state, setState = React.useState(false)
		callback = React.useCallback(function()
			if ref ~= nil then
				ref.current = false
			end
			setState(true)
		end, { setState })
	end

	local preview = if isCreate
		then React.createElement(Sheet.Root, {
			isOpen = state,
			onClose = function()
				if not FFlagBuildExperienceDevProductRecovery and not state and not isDisabled then
					props.onApprove()
				end
				setState(false)
			end,
			snapPoints = { 0.5, 1 },
			testId = `{testId}-preview`,
		}, {
			Header = React.createElement(Sheet.Header, nil, {
				Title = React.createElement(Text, {
					Text = props.name or localization.defaultName,
					tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
				}),
			}),
			Content = React.createElement(Sheet.Content, nil, {
				Details = React.createElement(
					View,
					{ tag = "col align-x-center gap-large size-full-0 auto-y" },
					{
						Image = if props.imageAssetId ~= nil
							then React.createElement(Image, {
								LayoutOrder = 1,
								Image = `rbxassetid://{props.imageAssetId}`,
								ScaleType = Enum.ScaleType.Fit,
								tag = "size-3000-3000 radius-medium",
								testId = `{testId}-preview-image`,
							})
							else React.createElement(Image, {
								LayoutOrder = 1,
								Image = assetId,
								ScaleType = Enum.ScaleType.Fit,
								tag = "size-3000-3000 content-emphasis",
								testId = `{testId}-preview-image`,
							}),
						Price = React.createElement(Text, {
							LayoutOrder = 2,
							Text = summaryText(
								props,
								localizationRoact,
								localization.defaultName,
								localization.unavailablePrice
							),
							tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-emphasis",
							testId = `{testId}-preview-summary`,
						}),
						Description = React.createElement(Text, {
							LayoutOrder = 3,
							Text = props.description or "",
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
							testId = `{testId}-preview-description`,
						}),
					}
				),
			}),
			Actions = if not isDisabled
				then React.createElement(Sheet.Actions, nil, {
					Create = React.createElement(Button, {
						text = if canRetry then localization.retry else localization.create,
						size = InputSize.Large,
						variant = ButtonVariant.Emphasis,
						fillBehavior = FillBehavior.Fill,
						isDisabled = not state,
						onActivated = function()
							if isDisabled or not state then
								return
							end
							if ref ~= nil then
								if ref.current then
									return
								end
								ref.current = true
								props.onApprove()
							end
							setState(false)
						end,
						testId = `{testId}-create-button`,
					}),
				})
				else nil,
		})
		else nil

	local callback2 = React.useCallback(function()
		if isDisabled then
			return
		end
		props.onApprove()
	end, { isDisabled, props.onApprove })

	local onActivated = React.useCallback(function()
		if isDisabled then
			return
		end
		props.onReject()
	end, { isDisabled, props.onReject })

	local element = React.createElement(AgentCardActions, {
		layoutOrder = if FFlagBuildExperienceDevProductRecovery then 5
			elseif not isCreate and props.imageAssetId ~= nil then 4
			else 3,
	}, {
		Approve = React.createElement(Button, {
			LayoutOrder = 1,
			text = if canRetry then localization.retry
				elseif isCreate then localization.preview
				else localization.approve,
			size = InputSize.Small,
			variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
			fillBehavior = FillBehavior.Fill,
			isDisabled = if isCreate then isPending or isReadOnly else isDisabled,
			onActivated = if isCreate and not canRetry then callback else callback2,
			testId = if isCreate then `{testId}-preview-button` else `{testId}-approve-button`,
		}),
		Reject = if not isCreate or not isActionDisabled
			then React.createElement(Button, {
				LayoutOrder = 2,
				text = localization.reject,
				size = InputSize.Small,
				variant = ButtonVariant.Standard,
				fillBehavior = FillBehavior.Fill,
				isDisabled = isDisabled,
				onActivated = onActivated,
				testId = `{testId}-reject-button`,
			})
			else nil,
	})

	local usesCreateCardLayout = devProductSummary.usesCreateCardLayout(props)
	return React.createElement(AgentCard, {
		title = if usesCreateCardLayout
			then createCardTitle(props, localizationRoact, localization.defaultName, localization.unavailablePrice)
			elseif isCreate then props.name or localization.defaultName
			else localization.title,
		fitToContent = if isCreate or FFlagBuildExperienceMonetizationCardFixes then true else nil,
		textContent = if usesCreateCardLayout
			then props.description or ""
			else summaryText(props, localizationRoact, localization.defaultName, localization.unavailablePrice),
		layoutOrder = props.layoutOrder,
		testId = testId,
		footer = if FFlagBuildExperienceDevProductRecovery then element else nil,
	}, {
		Preview = preview,
		ImagePreview = if not isCreate and props.imageAssetId ~= nil
			then React.createElement(Image, {
				LayoutOrder = 3,
				Image = `rbxassetid://{props.imageAssetId}`,
				ScaleType = Enum.ScaleType.Fit,
				tag = "size-3000-3000 radius-medium",
				testId = `{testId}-image-preview`,
			})
			else nil,

		Error = if FFlagBuildExperienceDevProductRecovery and props.hasError and not isPending
			then React.createElement(Text, {
				LayoutOrder = 4,
				Text = (if props.errorCause ~= nil then localization[props.errorCause] else nil) or localization.error,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-alert",
				testId = `{testId}-error`,
			})
			else nil,

		Actions = if FFlagBuildExperienceDevProductRecovery then nil else element,
	})
end

return AgentDevProductCard