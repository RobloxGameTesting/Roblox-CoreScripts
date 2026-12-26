local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local Enums = require(AmpUpsell.Common.Enums)
local ActionTypeEnum = Enums.ActionTypeEnum
local ActionStatusEnum = Enums.ActionStatusEnum
local AccessResponseEnum = Enums.AccessResponseEnum
local UserSettingsSettingNameEnum = Enums.UserSettingsSettingNameEnum
local Types = require(AmpUpsell.Common.Types)
local LocalizationStrings = require(AmpUpsell.Common.LocalizationStrings)
local accountSettingsUpsellStringsFn = LocalizationStrings.accountSettingsUpsellStringsFn
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local Cryo = require(parent.Cryo)
local AnalyticsService = require(AmpUpsell.Analytics.AnalyticsService)
local sendModalActionEvent = require(AmpUpsell.Analytics.sendModalActionEvent)
local AmpApiProvider = require(AmpUpsell.Common.AmpApiProvider)
local AppScreens = require(AmpUpsell.Common.AppScreens)
local ErrorScreen = require(AmpUpsell.Components.ErrorScreen)
local useCompletionCallbackWithReturnPage = require(AmpUpsell.Common.useCompletionCallbackWithReturnPage)
local ApolloClient = require(parent.ApolloClient)
local useApolloClient = ApolloClient.useApolloClient
local SharedFlags = require(parent.SharedFlags)
local FFlagAmpWizardEntryPointEventCtxFallback = SharedFlags.FFlagAmpWizardEntryPointEventCtxFallback
local FFlagEnableAmpWizardDeepLink = SharedFlags.FFlagEnableAmpWizardDeepLink
local GetFFlagEnableAmpUpsellGql = require(AmpUpsell.Flags.GetFFlagEnableAmpUpsellGql)
local GetFFlagEnableAmpEmailUpsellSupport = require(AmpUpsell.Flags.GetFFlagEnableAmpEmailUpsellSupport)
local GetFFlagEnableAmpIDVUpsellSupport = require(AmpUpsell.Flags.GetFFlagEnableAmpIDVUpsellSupport)
local GetFFlagEnableAmpIDVUpsellPopOnCompletion = require(AmpUpsell.Flags.GetFFlagEnableAmpIDVUpsellPopOnCompletion)
local GetFFlagEnableAmpSubscriptionUpsell = require(AmpUpsell.Flags.GetFFlagEnableAmpSubscriptionUpsell)
local GetFFlagEnableAmpVPCPrologue = require(AmpUpsell.Flags.GetFFlagEnableAmpVPCPrologue)
local GetFFlagEnableAmpWizardInlineVPCForFAE = require(AmpUpsell.Flags.GetFFlagEnableAmpWizardInlineVPCForFAE)
local GetFFlagEnableAmpWizardVPCNavigationFix = require(AmpUpsell.Flags.GetFFlagEnableAmpWizardVPCNavigationFix)
local FFlagAmpWizardRetryKeepsNameSpace = require(AmpUpsell.Flags.FFlagAmpWizardRetryKeepsNameSpace)
local VPCPrologue = require(AmpUpsell.Components.Prologues.VPCPrologue)
local LoggingUtils = require(AmpUpsell.Common.LoggingUtils)
local logEventOnceIfEnabled = LoggingUtils.logEventOnceIfEnabled
local VPCApiProvider = require(AmpUpsell.Common.VPCApiProvider)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local VPCRequestTypeEnum = Enums.VPCRequestTypeEnum

local function VPCPrologueController(props)
	local options = props.options

	local onConfirm = React.useCallback(function()
		local actionProps = props.request.actionProps
		props.onDone()
		if options and options.onConfirm then
			options.onConfirm()
		end
		if props.request.openUpsellFn then
			props.request.openUpsellFn(actionProps)
		end
	end, { props.request, props.onDone, options })

	local onCancel = React.useCallback(function()
		props.onDone()
		if options and options.onCancel then
			options.onCancel()
		end
		props.handleCompletion(
			AccessResponseEnum.Denied,
			Cryo.Dictionary.join(props.actionsTaken, { [props.request.action] = ActionStatusEnum.Cancelled })
		)
	end, { props.handleCompletion, props.actionsTaken, props.onDone, props.request, options })

	return React.createElement(VPCPrologue, {
		recourseData = props.recourseData,
		onConfirm = onConfirm,
		onCancel = onCancel,
		config = if options then options.config else nil,
	})
end

local function getSuccessfulActions(actionsTaken)
	local successfulActions = {}
	for successfulAction, item in pairs(actionsTaken) do
		if item == ActionStatusEnum.Success then
			table.insert(successfulActions, successfulAction)
		end
	end
	return successfulActions
end

local function shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, p): boolean -- 5 equivalent calls inferred from this helper
	local action = p.action
	if vpcV2Launcher == nil or action ~= ActionTypeEnum.ParentConsent and action ~= ActionTypeEnum.ParentLink then
		return false
	end

	local parentConsentTypes = p.parentConsentTypes
	local parentConsentType = if parentConsentTypes then parentConsentTypes[1] else nil
	if parentConsentType == nil then
		return true
	end

	return vpcExcludedRequestTypes == nil or table.find(vpcExcludedRequestTypes, parentConsentType) == nil
end

local function WizardContainer(props)
	local navigation = useNavigation()
	local featureName = props.featureName
	local nameSpace = props.nameSpace
	local recourseData = props.recourseData
	local extraParameters = props.extraParameters

	local entryPointEventCtx = FFlagAmpWizardEntryPointEventCtxFallback
		and (props.entryPointEventCtx == nil or props.entryPointEventCtx == "")
		and "defaultLuaContext"
		or props.entryPointEventCtx
	local openUpsells = props.openUpsells
	local vpcV2Launcher = props.vpcV2Launcher
	local vpcExcludedRequestTypes = props.vpcExcludedRequestTypes
	local completionCallback = props.completionCallback
	local metadata = props.metadata
	local ampApiProvider = if props.ampApiProvider then props.ampApiProvider else AmpApiProvider
	local v = if props.analyticsService then props.analyticsService else AnalyticsService.EventStream
	local fn = if props.openAccountSettingsUpsell then props.openAccountSettingsUpsell else navigation.push
	local isInExperienceEntry = if props.isInExperienceEntry then props.isInExperienceEntry else false

	local roactService = useRoactService(RoactNetworking)
	local actionsTaken, setActionsTaken = React.useState({})
	local state, setState = React.useState(false)

	local request, setRequest = React.useState(nil)
	local state2, setState2 = React.useState(nil)
	local apolloClient = useApolloClient()

	local completionCallbackWithReturnPage = useCompletionCallbackWithReturnPage(
		navigation,
		completionCallback,
		metadata
	)
	local handleCompletion =
		if FFlagEnableAmpWizardDeepLink then completionCallbackWithReturnPage else completionCallback

	local callback = React.useCallback(function(p)
		if not shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, p) then -- inferred equivalent call
			navigation.pop()
		end
	end, { navigation.pop, vpcV2Launcher, vpcExcludedRequestTypes })

	local callback2 = React.useCallback(
		function(_, p)
			local action = p.action
			if action == ActionTypeEnum.Phone then
				return {
					eventContext = "AmpUpsell",
					origin = AppScreens.AmpWizardContainer,
					onSuccess = function()
						setActionsTaken(
							Cryo.Dictionary.join(actionsTaken, { [ActionTypeEnum.Phone] = ActionStatusEnum.Success })
						)
					end,
					onFailure = function()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, { [ActionTypeEnum.Phone] = ActionStatusEnum.Failure })
						)
					end,
					onCancelled = function()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, { [ActionTypeEnum.Phone] = ActionStatusEnum.Cancelled })
						)
					end,
				}
			end
			if GetFFlagEnableAmpEmailUpsellSupport() and action == ActionTypeEnum.AddedEmail then
				return {
					eventContext = "AmpUpsell",
					closeOnEmailUpdate = true,
					addEmailOver13TextKey = "Feature.VerificationUpsell.Description.IDVerificationAddEmailText",
					addEmailUnder13TextKey = "Feature.VerificationUpsell.Description.IDVerificationAddEmailText",
					addEmailTitleKey = "Feature.VerificationUpsell.Heading.AddEmail",
					successCallback = function(_)
						setActionsTaken(
							Cryo.Dictionary.join(actionsTaken, { [ActionTypeEnum.Email] = ActionStatusEnum.Success })
						)
					end,
					failureCallback = function()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, { [ActionTypeEnum.Phone] = ActionStatusEnum.Failure })
						)
					end,
					closeCentralOverlay = function() end,
				}
			end
			if GetFFlagEnableAmpIDVUpsellSupport() and action == ActionTypeEnum.GovernmentId then
				return {
					featureName = featureName,
					entryPointEventCtx = entryPointEventCtx,
					metadata = metadata,
					onSuccess = function()
						if GetFFlagEnableAmpIDVUpsellPopOnCompletion() then
							navigation.pop()
						end
						setActionsTaken(
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.GovernmentId] = ActionStatusEnum.Success,
							})
						)
					end,
					onFailure = function()
						if GetFFlagEnableAmpIDVUpsellPopOnCompletion() then
							navigation.pop()
						end
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.GovernmentId] = ActionStatusEnum.Failure,
							})
						)
					end,
					onCancelled = function()
						if GetFFlagEnableAmpIDVUpsellPopOnCompletion() then
							navigation.pop()
						end
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.GovernmentId] = ActionStatusEnum.Cancelled,
							})
						)
					end,
				}
			end
			if action == ActionTypeEnum.ParentConsent or action == ActionTypeEnum.ParentLink then
				return {
					recourseAction = p.action,
					parentConsentTypes = p.parentConsentTypes,
					recourseData = recourseData,
					entryPointEventCtx = entryPointEventCtx,
					isInExperienceEntry = isInExperienceEntry,
					onCancel = function()
						if GetFFlagEnableAmpWizardVPCNavigationFix() then
							callback(p)
						end
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, { [action] = ActionStatusEnum.Cancelled })
						)
					end,
					onSuccess = function()
						if GetFFlagEnableAmpWizardVPCNavigationFix() then
							callback(p)
						end
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, { [action] = ActionStatusEnum.Success })
						)
					end,
					onRetryAmp = function()
						callback(p)
						setActionsTaken(
							Cryo.Dictionary.join(actionsTaken, { [action] = ActionStatusEnum.RetryRequested })
						)
					end,
				}
			elseif action == ActionTypeEnum.AgeEstimation then
				return {
					featureName = featureName,
					entryPointEventCtx = entryPointEventCtx,
					metadata = metadata,
					skipFacialAgeEstimationWebLinkModal = props.skipFacialAgeEstimationWebLinkModal,
					onSuccess = function()
						logEventOnceIfEnabled("complete_flow_with_success")
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Granted,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.AgeEstimation] = ActionStatusEnum.Success,
							})
						)
					end,
					onFailure = function()
						logEventOnceIfEnabled("complete_flow_with_error")
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.AgeEstimation] = ActionStatusEnum.Failure,
							})
						)
					end,
					onCancel = function()
						logEventOnceIfEnabled("complete_flow_with_cancel")
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.AgeEstimation] = ActionStatusEnum.Cancelled,
							})
						)
					end,
					onRetry = function()
						navigation.pop()
						setActionsTaken(
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.AgeEstimation] = ActionStatusEnum.RetryRequested,
							})
						)
					end,
				}
			end
			if GetFFlagEnableAmpSubscriptionUpsell() and action == ActionTypeEnum.Subscription then
				return {
					purchaseUIOptions = recourseData and recourseData.purchaseUIOptions,
					surfaceName = recourseData and recourseData.surfaceName,
					surfaceContext = recourseData and recourseData.surfaceContext,
					analyticsContext = recourseData and recourseData.analyticsContext,
					onSuccess = function()
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Granted,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.Subscription] = ActionStatusEnum.Success,
							})
						)
					end,
					onFailure = function()
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.Subscription] = ActionStatusEnum.Failure,
							})
						)
					end,
					onCancel = function()
						navigation.pop()
						handleCompletion(
							AccessResponseEnum.Denied,
							Cryo.Dictionary.join(actionsTaken, {
								[ActionTypeEnum.Subscription] = ActionStatusEnum.Cancelled,
							})
						)
					end,
				}
			end
			return {}
		end,
		{ actionsTaken, handleCompletion, callback }
	)

	local callback3 = React.useCallback(function(p)
		if shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, p) then -- inferred equivalent call
			return vpcV2Launcher
		end

		local action = p.action

		if action == ActionTypeEnum.UserSettings then
			local userSettings = p.userSettings
			if userSettings and userSettings.settingName == UserSettingsSettingNameEnum.AllowFacialAgeEstimation then
				return nil
			end
		end

		return openUpsells[action]
	end, { openUpsells, vpcV2Launcher, vpcExcludedRequestTypes })

	local callback4 = React.useCallback(function(_, list)
		if list == nil or #list == 0 then
			setState(true)
			return
		end
		local item = list[1]
		local action = item.action

		local openUpsellFn = callback3(item)
		if openUpsellFn ~= nil then
			local actionProps = callback2(action, item)
			local isParentConsent = action == ActionTypeEnum.ParentConsent or action == ActionTypeEnum.ParentLink

			if
				props.usePrologue
				and isParentConsent
				and GetFFlagEnableAmpVPCPrologue()
				and not shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, item) -- inferred equivalent call
			then
				setRequest({ action = action, actionProps = actionProps, openUpsellFn = openUpsellFn })
			else
				openUpsellFn(actionProps)
			end
			return
		end

		if GetFFlagEnableAmpWizardInlineVPCForFAE() and action == ActionTypeEnum.UserSettings then
			local userSettings = item.userSettings
			if userSettings and userSettings.settingName == UserSettingsSettingNameEnum.AllowFacialAgeEstimation then
				setState2(item)
				return
			end
		end

		if action == ActionTypeEnum.Subscription then
			handleCompletion(AccessResponseEnum.Denied, actionsTaken)
			return
		end

		local localizationStrings = accountSettingsUpsellStringsFn(item)
		if not localizationStrings then
			handleCompletion(AccessResponseEnum.Error, actionsTaken)
			return
		end

		fn({
			featureName = featureName,
			localizationStrings = localizationStrings,
			onCloseModal = function()
				navigation.pop()
				handleCompletion(
					AccessResponseEnum.Denied,
					Cryo.Dictionary.join(actionsTaken, { [action] = ActionStatusEnum.Cancelled })
				)
			end,
		})
	end, {
		actionsTaken,
		handleCompletion,
		featureName,
		callback2,
		navigation.pop,
		fn,
		callback3,
		props.usePrologue,
		vpcV2Launcher,
		vpcExcludedRequestTypes,
		setState2,
	})

	local callback5 = React.useCallback(function(a, b)
		setState(false)
		logEventOnceIfEnabled("amp_feature_access_init")
		local v
		if GetFFlagEnableAmpUpsellGql() then
			v = ampApiProvider.upsellFeatureAccessGql(
				apolloClient,
				a,
				getSuccessfulActions(actionsTaken),
				b,
				extraParameters
			)
		else
			v = ampApiProvider.upsellFeatureAccess(
				a,
				getSuccessfulActions(actionsTaken),
				b,
				extraParameters
			)
		end
		if v.access == AccessResponseEnum.Error then
			setState(true)
		elseif v.access == AccessResponseEnum.Actionable then
			logEventOnceIfEnabled("amp_feature_access_actionable")
			callback4(v.recourse, v.recourses)
		elseif v.access == AccessResponseEnum.Granted then
			logEventOnceIfEnabled("amp_feature_access_granted")
			handleCompletion(AccessResponseEnum.Granted, actionsTaken)
		elseif v.access == AccessResponseEnum.Denied then
			logEventOnceIfEnabled("amp_feature_access_denied")
			handleCompletion(AccessResponseEnum.Denied, actionsTaken)
		else
			handleCompletion(AccessResponseEnum.Pending, actionsTaken)
		end
	end, { ampApiProvider, extraParameters, handleCompletion })

	React.useEffect(function()
		sendModalActionEvent(v, AppScreens.AmpWizardContainer, featureName, "Shown")
	end, { v })

	React.useEffect(function()
		callback5(featureName, nameSpace)
	end, { actionsTaken, featureName, callback5, nameSpace })

	React.useEffect(
		function()
			if not GetFFlagEnableAmpWizardInlineVPCForFAE() or state2 == nil then
				return
			end

			local function faeRecourse(action) -- 2 equivalent calls inferred from this helper
				return {
					action = action,
					parentConsentTypes = { VPCRequestTypeEnum.UpdateUserSetting },
				}
			end

			local function buildFAEProps(p)
				local result = callback2(p.action, p)

				local joined = Cryo.Dictionary.join(recourseData or {}, { allowFacialAgeEstimation = "Enabled" })
				return Cryo.Dictionary.join(result, { recourseData = joined })
			end

			VPCApiProvider.getLinkedParentEmails(roactService)
				:andThen(function(p)
					local len = p.parentEmails and #p.parentEmails or 0

					local action
					if len > 0 then
						action = ActionTypeEnum.ParentConsent
					else
						action = ActionTypeEnum.ParentLink
					end
					local faeRecourse2 = faeRecourse(action) -- inferred equivalent call
					local faeProps = buildFAEProps(faeRecourse2)
					local openUpsellFn = callback3(faeRecourse2)
					if openUpsellFn == nil then
						setState(true)
						setState2(nil)
						return
					end

					if
						GetFFlagEnableAmpVPCPrologue()
						and not shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, faeRecourse2) -- inferred equivalent call
					then
						setRequest({ action = action, actionProps = faeProps, openUpsellFn = openUpsellFn })
					else
						openUpsellFn(faeProps)
					end
					setState2(nil)
				end)
				:catch(function(_)
					local faeRecourse2 = faeRecourse(ActionTypeEnum.ParentLink) -- inferred equivalent call
					local faeProps = buildFAEProps(faeRecourse2)
					local openUpsellFn = callback3(faeRecourse2)
					if openUpsellFn == nil then
						setState(true)
					elseif
						GetFFlagEnableAmpVPCPrologue()
						and not shouldUseVpcV2(vpcV2Launcher, vpcExcludedRequestTypes, faeRecourse2) -- inferred equivalent call
					then
						setRequest({
							action = ActionTypeEnum.ParentLink,
							actionProps = faeProps,
							openUpsellFn = openUpsellFn,
						})
					else
						openUpsellFn(faeProps)
					end
					setState2(nil)
				end)
		end,
		{
			state2,
			roactService,
			callback2,
			openUpsells,
			recourseData,
			callback3,
			vpcV2Launcher,
			vpcExcludedRequestTypes,
		}
	)

	if GetFFlagEnableAmpVPCPrologue() and request then
		return React.createElement(VPCPrologueController, {
			request = request,
			recourseData = recourseData,
			handleCompletion = handleCompletion,
			actionsTaken = actionsTaken,
			options = props.prologueOptions,
			onDone = function()
				setRequest(nil)
			end,
		})
	end

	if state then
		return React.createElement(ErrorScreen, {
			featureName = featureName,
			onRetry = function()
				setState(false)
				if FFlagAmpWizardRetryKeepsNameSpace then
					callback5(featureName, nameSpace)
				else
					callback5(featureName)
				end
			end,
			onCancel = function()
				handleCompletion(AccessResponseEnum.Denied, actionsTaken)
			end,
		})
	end

	return React.createElement(Loading, {
		size = IconSize.Medium,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

return WizardContainer