local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local View = Foundation.View
local Text = Foundation.Text
local FillBehavior = Foundation.Enums.FillBehavior
local Enums = Foundation.Enums
local IconVariant = Foundation.Enums.IconVariant
local getIconRichText = Foundation.Utility.getIconRichText

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local TransferRobuxHeader = require(CurrencyTransfers.Components.Generic.TransferRobuxHeader)
local TransferProfileThumbnail = require(CurrencyTransfers.Components.Generic.TransferProfileThumbnail)
local RobuxText = require(CurrencyTransfers.Components.Generic.RobuxText)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local setTransferPromptState = require(CurrencyTransfers.Actions.Send.setTransferPromptState)
local processTransfer = require(CurrencyTransfers.Actions.Send.processTransfer)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)
local TransferBenefitSource = require(CurrencyTransfers.Enums.TransferBenefitSource)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)
local formatNumber = require(CurrencyTransfers.Utils.formatNumber)
local FFlagShowRemainingTransfersForNonPlus = require(CurrencyTransfers.Flags.FFlagShowRemainingTransfersForNonPlus)

local GetFFlagCurrencyTransferFlowUIImprovementFix = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFlowUIImprovementFix)

local GetFIntCurrencyTransferDeveloperCommissionRate = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferDeveloperCommissionRate)
local GetFIntCurrencyTransferPlatformFeeRate = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferPlatformFeeRate)
local GetFFlagCurrencyTransferFocusNavigation = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFocusNavigation)
local useTransferSheetFocus = require(CurrencyTransfers.Hooks.useTransferSheetFocus)

local function TransferRobuxConfirmSheet(_)
	local localization = useLocalization(TransferLocalizationKeys.Presets.TransferRobuxConfirmSheet)

	local transferStore = useTransferStore()

	React.useEffect(function()
		logCurrencyTransferCounter(transferStore, CurrencyTransferTelemetry.CurrencyTransferConfirmSheetShownCounter)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.confirm_shown)
		end
		return nil
	end, { transferStore })

	local robuxBalanceAmount = SignalsReact.useSignalState(transferStore.getRobuxBalanceAmount) or 0
	local amount = SignalsReact.useSignalState(transferStore.getSelectedAmount) or 0
	local userRelationshipDetail = transferStore.getUserRelationshipDetail(false)
	local recipient = transferStore.getRecipient(false)
	local transferOrigination = transferStore.getTransferOrigination(false)
	local isInExperience = transferOrigination == TransferOrigination.InExperience

	local signalState
	if FFlagShowRemainingTransfersForNonPlus then
		signalState = SignalsReact.useSignalState(transferStore.getTransferBenefitSource)
	end

	local signalState2
	if FFlagShowRemainingTransfersForNonPlus then
		signalState2 = SignalsReact.useSignalState(transferStore.getNumFreeTransfersRemaining)
	end

	local v = FFlagShowRemainingTransfersForNonPlus
		and isInExperience
		and signalState == TransferBenefitSource.Free
		and signalState2 ~= nil
	local numFreeTransfersRemaining
	if v and signalState2 ~= 1 then
		numFreeTransfersRemaining = formatNumber(LocalizationService.RobloxLocaleId, signalState2)
	end

	local localization2 = useLocalization({
		AgeEstimationFreeTransfersRemaining = if v and numFreeTransfersRemaining ~= nil and signalState2 ~= 1
			then {
				"Features.Transfers.RobuxTransfer.Disclaimer.AgeEstimationTransferFreeRemaining",
				numFreeTransfersRemaining = numFreeTransfersRemaining,
			}
			else nil,

		AgeEstimationFreeTransfersRemainingSingular = v
			and signalState2 == 1
			and "Features.Transfers.RobuxTransfer.Disclaimer.AgeEstimationFreeRemainingSingular"
			or nil,
	})

	local triggerOnClose = transferStore.triggerOnClose
	local ref, ref2
	if GetFFlagCurrencyTransferFocusNavigation() then
		ref, ref2 = useTransferSheetFocus(triggerOnClose)
	end
	local year = os.date("*t").year

	local state, setState = React.useState(userRelationshipDetail)
	local state2, setState2 = React.useState(recipient)

	React.useEffect(function()
		if userRelationshipDetail then
			setState(userRelationshipDetail)
		end
	end, { userRelationshipDetail })

	React.useEffect(function()
		if recipient then
			setState2(recipient)
		end
	end, { recipient })

	local result = React.useMemo(
		function()
			if GetFFlagCurrencyTransferFlowUIImprovementFix() then
				if not state or not state.friendSinceDate then
					return localization.NewConnection
				end
				local friendSinceDate = state.friendSinceDate
				local now = os.time()
				local result = os.time({
					year = friendSinceDate.year,
					month = friendSinceDate.month,
					day = friendSinceDate.day,
					hour = 0,
					min = 0,
					sec = 0,
				})
				local days = math.floor((now - result) / 86400)
				if days < 1 then
					return localization.NewConnection
				end
				local result2 = os.date("*t", now)
				local v = (result2.year - friendSinceDate.year) * 12 + (result2.month - friendSinceDate.month)
				if result2.day < friendSinceDate.day then
					v -= 1
				end
				if v >= 12 then
					local rounded = math.floor(v / 12)
					return string.gsub(localization.ConnectedYear, "{year}", tostring(rounded))
				elseif v >= 1 then
					if v <= 1 then
						return string.gsub(localization.ConnectedMonthsSingular, "{amount}", tostring(v))
					end
					return string.gsub(localization.ConnectedMonths, "{amount}", tostring(v))
				end
				if days <= 1 then
					return string.gsub(localization.ConnectedDaysSingular, "{amount}", tostring(days))
				end
				return string.gsub(localization.ConnectedDays, "{amount}", tostring(days))
			end

			if not state or not state.friendSinceYear then
				return localization.NewConnection
			end
			local friendSinceYear = state.friendSinceYear
			local difference = year - friendSinceYear
			if difference == 0 then
				return localization.NewConnection
			end
			return string.gsub(localization.ConnectedYear, "{year}", tostring(difference))
		end,
		{
			year,
			state,
			localization.ConnectedYear,
			localization.ConnectedMonths,
			localization.ConnectedMonthsSingular,
			localization.ConnectedDays,
			localization.ConnectedDaysSingular,
			localization.NewConnection,
		}
	)

	local text = React.useMemo(
		function()
			local mutualFriendsCount = state.mutualFriendsCount

			if GetFFlagCurrencyTransferFlowUIImprovementFix() and state.areFriends and mutualFriendsCount <= 1 then
				return string.gsub(localization.MutualConnectionSingular, "{amount}", tostring(mutualFriendsCount))
			end
			return string.gsub(localization.MutualConnection, "{amount}", tostring(mutualFriendsCount))
		end,
		{
			state.mutualFriendsCount,
			state.areFriends,
			localization.MutualConnection,
			localization.MutualConnectionSingular,
		}
	)

	local text2 = React.useMemo(function()
		return string.gsub(localization.JoinedInYear, "{year}", tostring(state.userAccountSinceYear))
	end, { state.userAccountSinceYear })

	local text3 = React.useMemo(
		function()
			if GetFFlagCurrencyTransferFlowUIImprovementFix() then
				if isInExperience and amount then
					local fIntCurrencyTransferDeveloperCommissionRate = GetFIntCurrencyTransferDeveloperCommissionRate()
					local fIntCurrencyTransferPlatformFeeRate = GetFIntCurrencyTransferPlatformFeeRate()
					local rounded = math.ceil(
						amount
							* (
								1
								- (fIntCurrencyTransferDeveloperCommissionRate + fIntCurrencyTransferPlatformFeeRate)
									/ 100
							)
					)
					local fIntCurrencyTransferDeveloperCommissionRate2 = GetFIntCurrencyTransferDeveloperCommissionRate()
					local text = string.gsub(localization.RecipientWillGetInGame, "{amount}", tostring(rounded))
					text = string.gsub(
						text,
						"{commissionPercentage}",
						tostring(fIntCurrencyTransferDeveloperCommissionRate2)
					)
					return text
				elseif amount then
					return string.gsub(localization.RecipientWillGetInApp, "{amount}", tostring(amount))
				end
				return nil
			end

			if not isInExperience or not amount then
				return nil
			end
			local fIntCurrencyTransferDeveloperCommissionRate = GetFIntCurrencyTransferDeveloperCommissionRate()
			local fIntCurrencyTransferPlatformFeeRate = GetFIntCurrencyTransferPlatformFeeRate()
			local rounded = math.ceil(
				amount * (1 - (fIntCurrencyTransferDeveloperCommissionRate + fIntCurrencyTransferPlatformFeeRate) / 100)
			)
			return (string.gsub(localization.RecipientWillGet, "{amount}", tostring(rounded)))
		end,
		{
			isInExperience,
			amount,
			localization.RecipientWillGet,
			localization.RecipientWillGetInGame,
			localization.RecipientWillGetInApp,
			GetFFlagCurrencyTransferFlowUIImprovementFix(),
		}
	)

	local tag = GetFFlagCurrencyTransferFlowUIImprovementFix()
		and "size-full-0 auto-y text-body-small text-wrap text-align-x-center content-default"
		or "auto-xy text-caption-small text-align-x-center content-muted"

	local tag2 = GetFFlagCurrencyTransferFlowUIImprovementFix()
		and "col align-x-center align-y-center size-full-0 auto-y radius-medium bg-shift-100 padding-large"
		or "col align-x-center align-y-center size-full-2000 radius-medium bg-shift-100"

	local udim = if GetFFlagCurrencyTransferFlowUIImprovementFix() then nil else UDim2.new(1, 0, 0, 250)
	local tag3 = GetFFlagCurrencyTransferFlowUIImprovementFix()
		and "col gap-xlarge align-x-center bg-shift-100 size-full-0 auto-y radius-medium padding-large"
		or "col gap-xlarge align-x-center bg-shift-100 align-y-center radius-medium padding-large"

	local v2 = GetFFlagCurrencyTransferFlowUIImprovementFix() and not state.areFriends

	local text4 = localization.AgeEstimationDisclaimer
	if v then
		if signalState2 == 1 then
			text4 = localization2.AgeEstimationFreeTransfersRemainingSingular
		else
			text4 = localization2.AgeEstimationFreeTransfersRemaining
		end
	end

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		onClose = triggerOnClose,
		ref = ref,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			TransferRobuxHeader = React.createElement(TransferRobuxHeader, {
				titleText = localization.SendRobux,
				robuxBalanceAmount = robuxBalanceAmount,
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				SheetContentContainer = React.createElement(
					View,
					{ tag = "col gap-large auto-y size-full-0 align-x-center" },
					{
						ProfileCard = React.createElement(View, {
							Size = udim,
							tag = tag3,
							LayoutOrder = 1,
						}, {
							RecipientProfile = if state2 and state2.targetId
								then React.createElement(TransferProfileThumbnail, {
									userId = tostring(state2.targetId),
									username = state2.targetName,
									displayName = state2.targetDisplayName,
									showUsername = true,
									size = UDim2.fromOffset(60, 60),
									layoutOrder = 1,
									thumbnailSize = Enum.ThumbnailSize.Size48x48,
								})
								else nil,

							InfoRow = React.createElement(
								View,
								{
									tag = "col gap-medium align-x-center align-y-start auto-y size-full-0",
									LayoutOrder = 2,
								},
								{
									FirstRow = React.createElement(
										View,
										{ tag = "row align-x-center align-y-center auto-xy", LayoutOrder = 1 },
										{
											ConnectedDetail = if state and state.areFriends
												then React.createElement(Text, {
													Text = `{getIconRichText(Enums.IconName.Calendar, IconVariant.Filled)} {result}`,
													tag = "auto-xy text-body-medium content-default text-no-wrap",
													RichText = true,
													LayoutOrder = 1,
												})
												else nil,

											Spacer = if state and state.areFriends
												then React.createElement(View, {
													tag = "auto-xy",
													Size = UDim2.new(0, 8, 0, 0),
													LayoutOrder = 2,
												})
												else nil,

											MutualDetail = React.createElement(Text, {
												Text = `{getIconRichText(Enums.IconName.TwoPeople, IconVariant.Filled)} {text}`,
												tag = "auto-xy text-body-medium content-default text-no-wrap",
												RichText = true,
												LayoutOrder = 3,
											}),
											Spacer2 = if v2
												then React.createElement(View, {
													tag = "auto-xy",
													Size = UDim2.new(0, 8, 0, 0),
													LayoutOrder = 4,
												})
												else nil,

											InlineJoinedDetail = if v2
												then React.createElement(Text, {
													Text = `{getIconRichText(Enums.IconName.CircleI, IconVariant.Filled)} {text2}`,
													tag = "auto-xy text-body-medium content-default text-no-wrap",
													RichText = true,
													LayoutOrder = 5,
												})
												else nil,
										}
									),

									JoinedDetail = if v2
										then nil
										else React.createElement(Text, {
											Text = `{getIconRichText(Enums.IconName.CircleI, IconVariant.Filled)} {text2}`,
											tag = "auto-xy text-body-medium content-default text-no-wrap padding-y-xsmall",
											RichText = true,
											LayoutOrder = 2,
										}),
								}
							),
						}),
						AmountDisplay = React.createElement(View, {
							tag = tag2,
							LayoutOrder = 2,
						}, {
							Amount = React.createElement(RobuxText, {
								amount = amount or 0,
								layoutOrder = 1,
							}),
							RecipientText = if text3
								then React.createElement(Text, {
									Text = text3,
									tag = tag,
									LayoutOrder = 2,
								})
								else nil,
						}),
					}
				),
			}
		),

		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				React.createElement(
					View,
					{ tag = "col align-x-center align-y-center gap-medium size-full-1000" },
					{
						React.createElement(
							View,
							{ tag = "row gap-small size-full-0 auto-y", LayoutOrder = 1 },
							{
								SendButton = React.createElement(Button, {
									LayoutOrder = 1,
									ref = ref2,
									text = localization.Send,
									onActivated = function()
										if amount and amount > robuxBalanceAmount then
											setTransferPromptState(
												transferStore,
												PromptState.TransferInsufficientBalance
											)
										else
											processTransfer(transferStore, amount or 0)
										end
									end,
									inputDelay = if isInExperience then 2.5 else nil,
									variant = ButtonVariant.Emphasis,
									fillBehavior = FillBehavior.Fill,
								}),
								EditButton = if not isInExperience
									then React.createElement(Button, {
										LayoutOrder = 2,
										text = localization.Edit,
										onActivated = function()
											setTransferPromptState(transferStore, PromptState.TransferInput)
										end,
										variant = ButtonVariant.Standard,
										fillBehavior = FillBehavior.Fill,
									})
									else nil,
							}
						),

						Disclaimer = React.createElement(Foundation.Text, {
							Text = text4,
							tag = "wrap size-full-0 auto-y text-caption-small text-wrap text-align-x-left",
							LayoutOrder = 2,
						}),
					}
				),
			}
		),
	})
end

return TransferRobuxConfirmSheet