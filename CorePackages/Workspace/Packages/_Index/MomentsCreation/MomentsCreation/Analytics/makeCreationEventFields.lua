local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local EventNames = MomentsCommon.Analytics.EventNames
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local GetFFlagEnableMomentTextGeneration = MomentsCommon.Flags.GetFFlagEnableMomentTextGeneration

local CreationFlowSteps = FunnelEventNames.CreationFlowSteps

local steps = {
	[EventNames.MomentsEditingFlowContinueToEditButtonPressed] = CreationFlowSteps.GalleryItemSelectedContinuePressed,
	[EventNames.MomentsEditingFlowContinueToDescriptionButtonPressed] = CreationFlowSteps.EditingScreenContinuePressed,
	[EventNames.MomentsEditingFlowPublished] = CreationFlowSteps.Published,

	[EventNames.EditingFlowGalleryPageAppear] = CreationFlowSteps.CreateIntent,
	[EventNames.EditingFlowEditPageAppear] = CreationFlowSteps.GalleryItemSelectedContinuePressed,
	[EventNames.EditingFlowPreviewPageAppear] = CreationFlowSteps.EditingScreenContinuePressed,
	[EventNames.MomentsEditingFlowExited] = CreationFlowSteps.CreateIntent,
}

local dict = {
	Gallery = CreationFlowSteps.GalleryItemSelectedContinuePressed,

	Preview = CreationFlowSteps.EditingScreenContinuePressed,
	Description = CreationFlowSteps.EditingScreenContinuePressed,
}

local function makeStepField(key: string)
	local step = steps[key]
	if step == nil then
		return {}
	end
	return { step = step }
end

local function makeStepFieldFromState(key: string?)
	local step = if key ~= nil then dict[key] else nil
	if step == nil then
		return {}
	end
	return { step = step }
end

local function makeToolField(p)
	if p == nil or p.kind == nil then
		return {}
	end
	return { tool = p.kind }
end

local function makeToolFieldFromKind(tool: string?) -- 2 equivalent calls inferred from this helper
	if tool == nil then
		return {}
	end
	return { tool = tool }
end

local function makeCreationBaseFields(creationSessionId: string?) -- 2 equivalent calls inferred from this helper
	if creationSessionId == nil then
		return {}
	end
	return { creationSessionId = creationSessionId }
end

local function makeVoiceEventFields(items)
	local toolFieldFromKind = makeToolFieldFromKind("voice") -- inferred equivalent call
	local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
	for k, creationBaseField in makeCreationBaseFields(sessionId) do -- inferred equivalent call
		toolFieldFromKind[k] = creationBaseField
	end
	if items ~= nil then
		for k, item in items do
			toolFieldFromKind[k] = item
		end
	end
	return toolFieldFromKind
end

local function makeTextOverlayEventFields(items)
	local toolFieldFromKind = makeToolFieldFromKind("text") -- inferred equivalent call
	local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
	for k, creationBaseField in makeCreationBaseFields(sessionId) do -- inferred equivalent call
		toolFieldFromKind[k] = creationBaseField
	end
	if items ~= nil then
		for k, item in items do
			toolFieldFromKind[k] = item
		end
	end
	return toolFieldFromKind
end

local function makeTextOverlayPublishSummaryFields(data)
	if data == nil then
		return {}
	end
	local v = {}
	local textOverlayStyle = data.textOverlayStyle
	if textOverlayStyle ~= nil then
		if textOverlayStyle.font ~= nil then
			v.font = textOverlayStyle.font.Name
		end
		if textOverlayStyle.fontSize ~= nil then
			v.fontSize = tostring(textOverlayStyle.fontSize)
		end
		if textOverlayStyle.fontColor ~= nil then
			v.color = "#" .. textOverlayStyle.fontColor:ToHex()
		end
		if textOverlayStyle.textXAlignment ~= nil then
			v.alignment = textOverlayStyle.textXAlignment.Name
		end
	end
	if data.rotation ~= nil then
		v.rotation = tostring(data.rotation)
	end
	if typeof(data.position) == "UDim2" then
		v.positionX = tostring(data.position.X.Scale)
		v.positionY = tostring(data.position.Y.Scale)
	end
	if data.scale ~= nil then
		v.scale = tostring(data.scale)
	end
	if next(v) == nil then
		return {}
	end
	return v
end

local function makeVoicePublishSummaryFields(data, ttsVideoDurationSeconds: number?, ttsDuration: number?)
	if data == nil then
		return {}
	end
	local v = {}
	if data.voiceId ~= nil then
		v.ttsVoiceId = tostring(data.voiceId)
	end
	if data.text ~= nil then
		v.ttsCharCount = tostring(utf8.len(data.text) or #data.text)
	end
	if ttsDuration ~= nil and ttsDuration > 0 then
		v.ttsDuration = tostring(ttsDuration)
	end
	local startTime = data.startTime or 0
	v.ttsStartTimeSeconds = tostring(startTime)
	if ttsVideoDurationSeconds ~= nil then
		v.ttsVideoDurationSeconds = tostring(ttsVideoDurationSeconds)
		v.ttsStartTimeFraction = tostring(if ttsVideoDurationSeconds > 0 then startTime / ttsVideoDurationSeconds else 0)
	end
	return v
end

local function enumName(captureType) -- 1 equivalent call inferred from this helper
	if typeof(captureType) == "EnumItem" then
		return captureType.Name
	elseif captureType == nil then
		return nil
	end
	return tostring(captureType)
end

local function makeCaptureDescriptorFields(data)
	local captureDescriptorFields = {
		sourcePlaceId = tostring(data.SourcePlaceId),
		localId = tostring(data.LocalId),
		captureType = enumName(data.CaptureType), -- inferred equivalent call
	}
	captureDescriptorFields.universeId = tostring(data.SourceUniverseId)
	return captureDescriptorFields
end

local function classifyGeneratedTextOutcome(p: string?, kind: string?): string -- 2 equivalent calls inferred from this helper
	if p == nil then
		return "none"
	elseif kind == p then
		return "verbatim"
	elseif kind ~= nil and kind ~= "" then
		return "edited"
	end
	return "discarded"
end

local function makeGeneratedTextOutcomeFields(p: string?, p2: string?, p3: string?, p4: string?)
	if not GetFFlagEnableMomentTextGeneration() then
		return {}
	end
	return {
		generatedDescriptionOutcome = classifyGeneratedTextOutcome(p, p2), -- inferred equivalent call
		generatedSummaryOutcome = classifyGeneratedTextOutcome(p3, p4), -- inferred equivalent call
	}
end

return {
	makeStepField = makeStepField,
	makeStepFieldFromState = makeStepFieldFromState,
	makeToolField = makeToolField,
	makeToolFieldFromKind = makeToolFieldFromKind,
	makeCreationBaseFields = makeCreationBaseFields,
	makeVoiceEventFields = makeVoiceEventFields,
	makeTextOverlayEventFields = makeTextOverlayEventFields,
	makeTextOverlayPublishSummaryFields = makeTextOverlayPublishSummaryFields,
	makeVoicePublishSummaryFields = makeVoicePublishSummaryFields,
	makeCaptureDescriptorFields = makeCaptureDescriptorFields,
	makeGeneratedTextOutcomeFields = makeGeneratedTextOutcomeFields,
	classifyGeneratedTextOutcome = classifyGeneratedTextOutcome,
	enumName = enumName,
}