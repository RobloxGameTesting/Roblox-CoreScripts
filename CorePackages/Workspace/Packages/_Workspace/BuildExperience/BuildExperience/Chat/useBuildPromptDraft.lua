local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceDeveloperProductContext = require(BuildExperience.Flags.FFlagBuildExperienceDeveloperProductContext)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local GetBuildPromptDraftStore = require(BuildExperience.Stores.GetBuildPromptDraftStore)
local chatTypes = require(script.Parent.chatTypes)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)

local function useBuildPromptDraft(
	universeId: number?,
	sessionId: string?,
	callback,
	callback2,
	flag: boolean?,
	current,
	p
)
	local buildPromptDraftStore = GetBuildPromptDraftStore()
	local signalState = SignalsReact.useSignalState(buildPromptDraftStore.getPendingDraft)
	local v
	if FFlagBuildExperienceDeveloperProductContext then
		local ref = React.useRef(current)
		ref.current = current
		v = ref
	end

	React.useEffect(
		function()
			if
				FFlagBuildExperienceMonetizationNativeUI
				and (flag == false or buildPromptDraftStore.getPendingDraft() ~= signalState)
			then
				return
			end

			if
				signalState == nil
				or signalState.universeId ~= universeId
				or signalState.sessionId ~= nil and signalState.sessionId ~= sessionId
				or not FFlagBuildExperienceDeveloperProductContext and signalState.resourceAttachments ~= nil
			then
				return
			end
			if FFlagBuildExperienceDeveloperProductContext and signalState.resourceAttachments ~= nil then
				local current = if v ~= nil then v.current else nil
				if current == nil then
					return
				end

				local v2 = if FFlagBuildChatAttachmentTelemetry then {} else nil
				if FFlagBuildChatAttachmentTelemetry then
					for _, resourceAttachment in signalState.resourceAttachments do
						local resourceAttachmentUri = chatTypes.getResourceAttachmentUri(resourceAttachment)
						if current.findComposerResourceAttachmentIndexByUri(resourceAttachmentUri) ~= nil then
							v2[resourceAttachmentUri] = true
						end
					end
				end
				current.clearComposerResourceAttachments()
				for _, resourceAttachment in signalState.resourceAttachments do
					if current.findComposerResourceAttachmentIndexByUri(
						chatTypes.getResourceAttachmentUri(resourceAttachment)
					) ~= nil then
						continue
					end

					if FFlagBuildChatAttachmentTelemetry then
						current.addComposerResourceAttachment(
							resourceAttachment,
							p,
							v2[chatTypes.getResourceAttachmentUri(resourceAttachment)] == true
						)
					else
						current.addComposerResourceAttachment(resourceAttachment)
					end
				end
			end

			callback(signalState.text)
			if signalState.autoSend == true and (callback2 == nil or not callback2()) then
				return
			end
			buildPromptDraftStore.consumeDraft(universeId, sessionId)
		end,
		if FFlagBuildExperienceMonetizationNativeUI then {
			signalState or false,
			buildPromptDraftStore,
			universeId or false,
			sessionId or false,
			callback,
			callback2 or false,
			flag ~= false,
		} else { signalState, buildPromptDraftStore, universeId, sessionId, callback, callback2 }
	)
end

return useBuildPromptDraft