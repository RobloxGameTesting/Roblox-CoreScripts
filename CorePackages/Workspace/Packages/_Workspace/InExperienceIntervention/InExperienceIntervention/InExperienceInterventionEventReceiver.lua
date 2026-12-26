local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local Chat = game:GetService("Chat")
local FeatureRestrictionManager = game:GetService("FeatureRestrictionManager")
local HttpService = game:GetService("HttpService")
local NotificationService = game:GetService("NotificationService")

local React = require(parent.React)

local dictationSafetyReminderSignal = require(parent.InterventionShared).Signals.dictationSafetyReminderSignal

local experienceChatInterventionShownSignal = require(parent.InterventionShared).Signals.experienceChatInterventionShownSignal
local constants = require(parent.InterventionShared).Utils.Constants
local determineUFRInterventionType = require(parent.InterventionShared).Utils.determineUFRInterventionType

local featureRestrictionDisplayDirectSignal = require(parent.UniversalFeatureRestrictions.featureRestrictionDisplayDirectSignal)
local featureRestrictionDisplaySignal = require(parent.UniversalFeatureRestrictions.featureRestrictionDisplaySignal)
local getModerationDetail = require(parent.InterventionShared).Http.GetModerationDetail
local InExperienceInterventionAnalytics = require(InExperienceIntervention.InExperienceInterventionAnalytics)
local InterventionAnalytics = require(parent.InterventionShared).InterventionAnalytics
local InterventionTreatmentConfigList = require(InExperienceIntervention.InterventionTreatmentConfigs.InterventionTreatmentConfigList)
local InterventionTypes = InterventionAnalytics.Constants.InterventionTypes

local GetFFlagGameJoinTimeoutChatAttemptEnabled = require(parent.SharedFlags).GetFFlagGameJoinTimeoutChatAttemptEnabled

local FFlagUFRRunUnlessFeatureRestricted = require(parent.UniversalFeatureRestrictions.FFlagUFRRunUnlessFeatureRestricted)

local FFlagExpChatDictationContinuousSafetyReminder = require(parent.SharedFlags).FFlagExpChatDictationContinuousSafetyReminder

local FFlagExpChatDictationStopOnSafetyIntervention = require(parent.SharedFlags).FFlagExpChatDictationStopOnSafetyIntervention

function InExperienceInterventionEventReceiver(props)
	React.useEffect(function()
		local robloxEventReceivedConnection = NotificationService.RobloxEventReceived:Connect(function(p)
			if p.namespace == constants.FEATURE_INTERV_SIGNAL_NAMESPACE then
				local success, result = pcall(function()
					return HttpService:JSONDecode(p.detail)
				end)

				if not success then
					return
				end

				for _, interventionTreatmentConfig in InterventionTreatmentConfigList do
					if interventionTreatmentConfig.shouldTriggerEventReceived(result) then
						interventionTreatmentConfig.onTriggerEventReceived(result)
					end
					if interventionTreatmentConfig.shouldTriggerVisualTreatment(result) then
						interventionTreatmentConfig.onTriggerVisualTreatment(props.uiStateDispatch, result)
					end
					if interventionTreatmentConfig.shouldTriggerBehavioralTreatment(result) then
						interventionTreatmentConfig.onTriggerBehavioralTreatment(result)
					end
				end
			end
		end)

		local timeoutChatAttemptConnection = Chat.TimeoutChatAttempt:Connect(function(_, endTime)
			props.uiStateDispatch({
				type = constants.UIStateActions.ToggleNotificationDialog,
				treatmentType = constants.TreatmentType.ChatTimeoutChatAttempt,
				endTime = endTime,
				isShown = true,
			})
			if FFlagExpChatDictationStopOnSafetyIntervention then
				experienceChatInterventionShownSignal:fire()
			end
		end)

		local timeoutChatAttemptConnection2
		if GetFFlagGameJoinTimeoutChatAttemptEnabled() then
			timeoutChatAttemptConnection2 = FeatureRestrictionManager.TimeoutChatAttempt:Connect(
				function(_, endTime)
					props.uiStateDispatch({
						type = constants.UIStateActions.ToggleNotificationDialog,
						treatmentType = constants.TreatmentType.ChatTimeoutGameJoin,
						endTime = endTime,
						isShown = true,
					})
					if FFlagExpChatDictationStopOnSafetyIntervention then
						experienceChatInterventionShownSignal:fire()
					end
				end
			)
		end

		local featureTimeoutAttemptConnection = FeatureRestrictionManager.FeatureTimeoutAttempt:Connect(
			function(_, p: number, p2: number, featureRestrictionAbuseVector)
				if featureRestrictionAbuseVector == Enum.FeatureRestrictionAbuseVector.ExperienceChat then
					props.uiStateDispatch({
						type = constants.UIStateActions.ToggleNotificationDialog,
						treatmentType = constants.TreatmentType.ChatTimeoutChatAttempt,
						endTime = p + p2,
						isShown = true,
					})
					if FFlagExpChatDictationStopOnSafetyIntervention then
						experienceChatInterventionShownSignal:fire()
					end
				end
			end
		)

		local showFeatureInterventionDetailsConnection = FeatureRestrictionManager.ShowFeatureInterventionDetails:Connect(
			function(featureRestrictionAbuseVector)
				if featureRestrictionAbuseVector == Enum.FeatureRestrictionAbuseVector.ExperienceChat then
					local moderationDetail

					getModerationDetail({ abuseVector = constants.AbuseVectorType.ExperienceChat }):andThen(function(p)
						moderationDetail = p
					end)
						:catch(function(err)
							InExperienceInterventionAnalytics.sendAnalyticsEvent(
								InExperienceInterventionAnalytics.Constants.EventTypes.GetModerationDetailFailed,
								nil,
								DateTime.now().UnixTimestampMillis,
								nil,
								nil,
								nil,
								err.error
							)
						end)
						:await()

					if not moderationDetail then
						return
					end

					if not moderationDetail.acknowledgeable then
						return
					end

					if FFlagExpChatDictationStopOnSafetyIntervention then
						experienceChatInterventionShownSignal:fire()
					end

					local punishmentTypeDescription = moderationDetail.punishmentTypeDescription
					local ufrInterventionType = determineUFRInterventionType(punishmentTypeDescription)

					if ufrInterventionType == InterventionTypes.UFRTimeout then
						props.uiStateDispatch({
							type = constants.UIStateActions.ToggleNotificationDialog,
							treatmentType = constants.TreatmentType.ChatTimeoutDialogV2,
							detail = { moderationDetail = moderationDetail },
							isShown = true,
						})
					elseif ufrInterventionType == InterventionTypes.UFRNudge then
						props.uiStateDispatch({
							type = constants.UIStateActions.ToggleNotificationDialog,
							treatmentType = constants.TreatmentType.ChatNudgeDialogV2,
							detail = { moderationDetail = moderationDetail },
							isShown = true,
						})
					end
				end
			end
		)

		local featureTimeoutRestoredConnection = FeatureRestrictionManager.FeatureTimeoutRestored:Connect(
			function(p)
				print("FeatureTimeoutRestored - Abuse Vector: ", p)
			end
		)

		local connection
		if FFlagExpChatDictationContinuousSafetyReminder then
			connection = dictationSafetyReminderSignal:connect(function()
				props.uiStateDispatch({
					type = constants.UIStateActions.ToggleNotificationDialog,
					treatmentType = constants.TreatmentType.DictationSafetyReminderToast,
					isShown = true,
				})
			end)
		end

		local connection2 = featureRestrictionDisplaySignal:connect(function(p)
			local abuseVector = p.abuseVector
			local options = p.options
			local moderationDetail

			getModerationDetail({ abuseVector = abuseVector }):andThen(function(p)
				moderationDetail = p
			end)
				:catch(function(err)
					InterventionAnalytics.sendAnalyticsEvent(
						InterventionAnalytics.TelemetryConfigs.GetModerationDetailFailed,
						{
							eventType = InterventionAnalytics.Constants.EventTypes.GetModerationDetailFailed,
							placement = constants.InterventionPlacementType.InExperience,
							renderedTimestamp = DateTime.now().UnixTimestampMillis,
							error = err.error,
							abuseVector = abuseVector,
						}
					)
				end)
				:await()

			if not moderationDetail or next(moderationDetail) == nil then
				return
			end

			props.uiStateDispatch({
				type = constants.UIStateActions.ToggleNotificationDialog,
				treatmentType = constants.TreatmentType.UniversalFeatureRestriction,
				detail = {
					moderationDetail = moderationDetail,
					options = options,
					abuseVector = abuseVector,
				},
				isShown = true,
			})
		end)

		local connection3 = featureRestrictionDisplayDirectSignal:connect(
			function(data)
				local abuseVector = data.abuseVector
				local moderationDetail = data.moderationDetail
				local options = data.options

				if not moderationDetail then
					return
				end

				props.uiStateDispatch({
					type = constants.UIStateActions.ToggleNotificationDialog,
					treatmentType = constants.TreatmentType.UniversalFeatureRestriction,
					detail = {
						moderationDetail = moderationDetail,
						options = options,
						abuseVector = abuseVector,
						onClosed = data.onClosed,
					},
					isShown = true,
				})

				if FFlagUFRRunUnlessFeatureRestricted and data.onHandled then
					data.onHandled()
				end
			end
		)

		return function()
			robloxEventReceivedConnection:Disconnect()
			timeoutChatAttemptConnection:Disconnect()
			if GetFFlagGameJoinTimeoutChatAttemptEnabled() then
				timeoutChatAttemptConnection2:Disconnect()
			end
			featureTimeoutAttemptConnection:Disconnect()
			showFeatureInterventionDetailsConnection:Disconnect()
			featureTimeoutRestoredConnection:Disconnect()
			if connection then
				connection:disconnect()
			end
			connection2:disconnect()
			connection3:disconnect()
		end
	end, {})

	return React.createElement("Frame", { BackgroundTransparency = 1 })
end
return InExperienceInterventionEventReceiver