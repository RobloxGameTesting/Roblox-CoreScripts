local CaptureService = game:GetService("CaptureService")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local normalizeMomentMetadata = require(MomentsCreation.Utils.normalizeMomentMetadata)
local completeMomentUpload = require(MomentsCreation.Upload.completeMomentUpload)
local Logger = require(MomentsCreation.Logger)
local fFlagMomentsTextOverlayV2Redesign = require(parent.MomentsCommon).Flags.FFlagMomentsTextOverlayV2Redesign
local GetFFlagMomentsUseUploadPostAsync = MomentsCommon.Flags.GetFFlagMomentsUseUploadPostAsync
local defineFastFlag = game:DefineFastFlag("MomentsPostUploadFailureReasons", false)
local makePostMetadata = require(MomentsCreation.Utils.makePostMetadata)
local FFlagMomentsCreationSessionId = require(MomentsCreation.Flags.FFlagMomentsCreationSessionId)
local FFlagMomentsPostFeedbackListener = require(parent.SharedFlags).FFlagMomentsPostFeedbackListener

local enumName = makeCreationEventFields.enumName

local game2 = game

local captureServiceUploadUniverseIdOverride = game:GetEngineFeature("CaptureServiceUploadUniverseIdOverride")

local captureServiceStartUploadCoreScriptBypass = game:GetEngineFeature("CaptureServiceStartUploadCoreScriptBypass")

game:DefineFastString("MomentsUploadUniverseId", "8357232245")
game:DefineFastInt("MomentsUploadPollIntervalSeconds", 5)
game:DefineFastInt("MomentsUploadMaxPollAttempts", 120)

local function logValue(value) -- 22 equivalent calls inferred from this helper
	local text = enumName(value) or "nil"
	text = string.gsub(text, "\r", "\\r")
	text = string.gsub(text, "\n", "\\n")
	return text
end

local function injectUniverseIdOverride(p) -- 1 equivalent call inferred from this helper
	local gameId = game2.GameId
	if gameId ~= nil and gameId > 0 then
		return p
	end
	local clone = table.clone(p)
	clone.universeIdOverride = tonumber(game:GetFastString("MomentsUploadUniverseId"))
	return clone
end

local function uploadMoment(
	data,
	p,
	p2,
	localizations,
	uploadStore,
	toastStore,
	feedStore,
	myCreationsStore,
	creationSessionId: string?,
	p3,
	p4
)
	local v = p3 or CaptureService
	local v2 = if captureServiceUploadUniverseIdOverride then injectUniverseIdOverride(p) else p -- inferred equivalent call
	local v3 = v2
	v2 = normalizeMomentMetadata(v2)

	Logger:debug(
		"event=upload_start CaptureServiceStartUploadCoreScriptBypass={} MomentsUseBackendPostStatusNotification={} localId={} captureType={} sourcePlaceId={} sourceUniverseId={}",
		logValue(captureServiceStartUploadCoreScriptBypass), -- inferred equivalent call
		logValue(true), -- inferred equivalent call
		logValue(data.LocalId), -- inferred equivalent call
		logValue(data.CaptureType), -- inferred equivalent call
		logValue(data.SourcePlaceId), -- inferred equivalent call
		logValue(data.SourceUniverseId) -- inferred equivalent call
	)

	uploadStore.setUploading()

	toastStore.triggerToast({
		title = localizations.publishingTitle,
		text = localizations.publishingBody,
	})

	local function publishFields(p) -- 5 equivalent calls inferred from this helper
		p.creationSessionId = creationSessionId
		return p
	end

	local function fireUploadFailed(state, err: string?) -- 9 equivalent calls inferred from this helper
		MomentsCommon.Analytics.reportMomentsCreationStep("upload", "failed", err)
		state.localId = tostring(data.LocalId)
		state.creationSessionId = creationSessionId
		fireAnalyticsEvent(EventNames.UploadCaptureFailed, state)
	end

	task.spawn(function()
		if GetFFlagMomentsUseUploadPostAsync() then
			Logger:debug("event=path_selected path=post_upload localId={}", logValue(data.LocalId)) -- inferred equivalent call

			local postMetadata = makePostMetadata(
				if fFlagMomentsTextOverlayV2Redesign then v3 else v2,
				data,
				creationSessionId
			)

			fireAnalyticsEvent(
				EventNames.EditingFlowMomentPublished,
				publishFields(makeCreationEventFields.makeCaptureDescriptorFields(data)) -- inferred equivalent call
			)

			local success, result = pcall(function()
				return (p4 or game:GetService("MomentsService")):CreatePostAsync(postMetadata)
			end)

			if success then
				Logger:debug(
					"event=post_upload_success localId={} assetId={}",
					logValue(data.LocalId), -- inferred equivalent call
					logValue(result.assetId) -- inferred equivalent call
				)

				if
					FFlagMomentsPostFeedbackListener
					and type(result.operationId) == "string"
					and result.operationId ~= ""
				then
					local setCorrelationId = uploadStore.setCorrelationId
					if setCorrelationId ~= nil then
						setCorrelationId(result.operationId)
					end
				end
				completeMomentUpload(result.assetId, {
					uploadStore = uploadStore,
					toastStore = toastStore,
					feedStore = feedStore,
					myCreationsStore = myCreationsStore,
					localizations = localizations,
					onPostedToFeed = function()
						local state = {
							assetId = tostring(result.assetId),
							localId = tostring(data.LocalId),
							captureType = enumName(data.CaptureType),
						}
						if FFlagMomentsCreationSessionId and result.operationId ~= nil and result.operationId ~= "" then
							state.correlationId = result.operationId
						end
						fireAnalyticsEvent(EventNames.EditingFlowMomentPostedToFeed, publishFields(state)) -- inferred equivalent call
					end,
				})
			else
				Logger:debug(
					"event=post_upload_failed localId={} error={}",
					logValue(data.LocalId), -- inferred equivalent call
					logValue(result) -- inferred equivalent call
				)

				uploadStore.setFailed("GenericFailure")
				toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })

				fireUploadFailed({ -- inferred equivalent call
					status = "GenericFailure",
					error = tostring(result),
					captureType = enumName(data.CaptureType),
				}, if defineFastFlag then require(MomentsCreation.Upload.classifyPostUploadError)(result) else "GenericFailure")
			end
		else
			if not captureServiceStartUploadCoreScriptBypass then
				Logger:debug("event=path_selected path=fallback localId={}", logValue(data.LocalId)) -- inferred equivalent call

				local success, result = pcall(function()
					v:UploadCaptureAndPostMoment(data, v2, p2)
				end)

				if success then
					fireAnalyticsEvent(
						EventNames.EditingFlowMomentPublished,
						publishFields(makeCreationEventFields.makeCaptureDescriptorFields(data)) -- inferred equivalent call
					)
				end
				if success then
					MomentsCommon.Analytics.reportMomentsCreationStep("upload", "success")
				else
					uploadStore.setFailed("GenericFailure")
					toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })
					local state = {
						error = tostring(result),
						captureType = enumName(data.CaptureType),
					}
					state.status = "GenericFailure"
					fireUploadFailed(state, "GenericFailure") -- inferred equivalent call
				end

				return
			end

			Logger:debug("event=path_selected path=two_phase localId={}", logValue(data.LocalId)) -- inferred equivalent call

			local success, result, v4 = pcall(function()
				return v:StartUploadCaptureAsync(data)
			end)

			if success then
				Logger:debug(
					"event=start_upload localId={} pcallSuccess=true status={}",
					logValue(data.LocalId), -- inferred equivalent call
					logValue(result) -- inferred equivalent call
				)
			else
				Logger:debug(
					"event=start_upload localId={} pcallSuccess=false status=pcall_error errorClass={}",
					logValue(data.LocalId), -- inferred equivalent call
					typeof(result)
				)
			end

			if not success then
				uploadStore.setFailed("StartUploadFailed")
				toastStore.triggerToast({
					title = localizations.failedTitle,
					text = localizations.failedBody,
				})

				local enumNames = {
					status = enumName(result),
					captureType = enumName(data.CaptureType),
				}
				enumNames.status = "StartUploadFailed"
				enumNames.error = tostring(result)
				fireUploadFailed(enumNames, "StartUploadFailed") -- inferred equivalent call
			else
				if result ~= Enum.UploadCaptureResult.Success then
					if result == Enum.UploadCaptureResult.CaptureModerated then
						toastStore.triggerToast({ title = localizations.removedTitle, text = localizations.removedBody })
					elseif result == Enum.UploadCaptureResult.UploadQuotaReached then
						toastStore.triggerToast({
							title = localizations.failedTitle,
							text = localizations.uploadQuotaReachedBody,
						})
					else
						toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })
					end
					uploadStore.setFailed(tostring(result))
					fireUploadFailed({ -- inferred equivalent call
						status = enumName(result),
						captureType = enumName(data.CaptureType),
					}, enumName(result))
					return
				end

				local success2, result2 = pcall(function()
					v:UploadCaptureAndPostMoment(data, v2, p2)
				end)

				Logger:debug(
					"event=registration localId={} pcallSuccess={} errorClass={}",
					logValue(data.LocalId), -- inferred equivalent call
					tostring(success2),
					success2 and "none" or typeof(result2)
				)

				if not success2 then
					uploadStore.setFailed("RegistrationFailed")
					toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })
					fireUploadFailed({ -- inferred equivalent call
						status = "RegistrationFailed",
						error = tostring(result2),
						captureType = enumName(data.CaptureType),
					}, "RegistrationFailed")
					return
				end

				fireAnalyticsEvent(
					EventNames.EditingFlowMomentPublished,
					publishFields(makeCreationEventFields.makeCaptureDescriptorFields(data)) -- inferred equivalent call
				)

				local flag = false
				local lastResult

				local momentsUploadPollIntervalSeconds = game:GetFastInt("MomentsUploadPollIntervalSeconds")
				local momentsUploadMaxPollAttempts = game:GetFastInt("MomentsUploadMaxPollAttempts")
				for i = 1, momentsUploadMaxPollAttempts do
					task.wait(momentsUploadPollIntervalSeconds)

					local success3, result3, assetId = pcall(function()
						return v:CheckUploadCaptureStatusAsync(v4)
					end)

					local v5 = not flag or success3 and result3 ~= lastResult
					local flag2 = not success3 or result3 ~= Enum.UploadCaptureResult.UploadPending
					local flag3 = i % 6 == 0

					if success3 then
						flag = true
						lastResult = result3
					end

					if i == 1 or v5 or flag2 or flag3 then
						if success3 then
							Logger:debug(
								"event=poll localId={} attempt={} pcallSuccess=true status={} assetId={} heartbeat={}",
								logValue(data.LocalId), -- inferred equivalent call
								tostring(i),
								logValue(result3), -- inferred equivalent call
								logValue(assetId), -- inferred equivalent call
								tostring(flag3 and not v5)
							)
						else
							Logger:debug(
								"event=poll localId={} attempt={} pcallSuccess=false status=pcall_error errorClass={}",
								logValue(data.LocalId), -- inferred equivalent call
								tostring(i),
								typeof(result3)
							)
						end
					end

					if not success3 then
						uploadStore.setFailed("PollError")
						toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })

						fireUploadFailed({ -- inferred equivalent call
							status = "PollError",
							error = tostring(result3),
							captureType = enumName(data.CaptureType),
						}, "PollError")
						return
					end

					if result3 == Enum.UploadCaptureResult.Success then
						completeMomentUpload(assetId, {
							uploadStore = uploadStore,
							toastStore = toastStore,
							feedStore = feedStore,
							myCreationsStore = myCreationsStore,
							localizations = localizations,
							onPostedToFeed = function()
								fireAnalyticsEvent(
									EventNames.EditingFlowMomentPostedToFeed,
									publishFields({ -- inferred equivalent call
										assetId = tostring(assetId),
										localId = tostring(data.LocalId),
										captureType = enumName(data.CaptureType),
									})
								)
							end,
						})
						return
					elseif result3 ~= Enum.UploadCaptureResult.UploadPending then
						if result3 == Enum.UploadCaptureResult.CaptureModerated then
							uploadStore.setFailed("Moderated")
							toastStore.triggerToast({
								title = localizations.removedTitle,
								text = localizations.removedBody,
							})
							fireUploadFailed({ -- inferred equivalent call
								status = enumName(result3),
								captureType = enumName(data.CaptureType),
							}, enumName(result3))
							return
						end
						uploadStore.setFailed(tostring(result3))
						toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })
						fireUploadFailed({ -- inferred equivalent call
							status = enumName(result3),
							captureType = enumName(data.CaptureType),
						}, enumName(result3))
						return
					end
				end

				Logger:debug(
					"event=poll_timeout localId={} attempts={}",
					logValue(data.LocalId), -- inferred equivalent call
					tostring(momentsUploadMaxPollAttempts)
				)

				uploadStore.setFailed("Timeout")
				toastStore.triggerToast({ title = localizations.failedTitle, text = localizations.failedBody })
				fireUploadFailed({ -- inferred equivalent call
					status = "Timeout",
					captureType = enumName(data.CaptureType),
				}, "Timeout")
			end
		end
	end)
end

return uploadMoment