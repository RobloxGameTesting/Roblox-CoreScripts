local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local FFlagBuildExperienceDevProductModerationReadback = require(BuildExperience.Flags.FFlagBuildExperienceDevProductModerationReadback)
local wasDeveloperProductTextModerated = require(BuildExperience.utils.wasDeveloperProductTextModerated)

local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)
local localToolOverlay = require(script.Parent.localToolOverlay)
local createManageDevProductStore = require(script.Parent.createManageDevProductStore)
local FFlagBuildExperienceDevProductRecovery = require(BuildExperience.Flags.FFlagBuildExperienceDevProductRecovery)

local FFlagBuildExperienceMonetizationFailureCauses = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationFailureCauses)

local FFlagBuildExperienceRemoveDevProductPriceCap = require(parent.SharedFlags).FFlagBuildExperienceRemoveDevProductPriceCap
local toolControllerUtils = require(script.Parent.toolControllerUtils)
local monetizationFailureCauses = require(BuildExperience.utils.monetizationFailureCauses)
local downloadGeneratedImageAsync = require(BuildExperience.utils.downloadGeneratedImageAsync)

local StudioManageDevProductTool = CreatorAgentChat.StudioManageDevProductTool
local Debug = CreatorAgentChat.debug
local awaitRequestState = toolControllerUtils.awaitRequestState
local getToolCallOrder = toolControllerUtils.getToolCallOrder

local manageDevProductStore = createManageDevProductStore()

local function awaitPromise(object)
	local v, currentErr
	local done = false
	object:andThen(function(p)
		v = p
		done = true
	end, function(err)
		currentErr = err
		done = true
	end)
	local endTime = os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
	while not done and os.clock() < endTime do
		task.wait()
	end
	if not done then
		object:cancel()
		currentErr = "The request timed out and its outcome is unknown. List developer products before retrying."
	end
	return v, currentErr
end

local function messageFromRejection(p) -- 1 equivalent call inferred from this helper
	if typeof(p) == "table" and typeof(p.errorMessage) == "string" then
		return p.errorMessage
	end
	if p == nil then
		return "The request timed out."
	end
	return tostring(p)
end

local function detailCodeForFailure(action: string, text: string): string
	local text2 = string.lower(text)
	if string.find(text2, "outcome is unknown", 1, true) then
		return "outcome_unknown"
	end
	if string.find(text2, "universe", 1, true) and string.find(text2, "publish", 1, true) then
		return "universe_not_published"
	end
	return action .. "_failed"
end

local function describeImageFailure(text: string?)
	if text == nil or string.find(string.lower(text), "outcome is unknown", 1, true) then
		return monetizationFailureCauses.MESSAGES.imageTimedOut
	end

	if monetizationFailureCauses.classify(text) ~= nil then
		return text
	end
	return monetizationFailureCauses.MESSAGES.imageFailed
end

local function awaitMutation(object)
	local v, v2 = awaitPromise(object)
	if v == nil then
		local product = if typeof(v2) == "table" then v2.product else nil
		local responseCode = if typeof(v2) == "table" then v2.responseCode else nil

		local text = FFlagBuildExperienceDevProductModerationReadback
			and typeof(v2) == "table"
			and v2.outcome == "unverified"
			and "readback_unverified"
			or nil
		return product, messageFromRejection(v2), product == nil and responseCode == 429, text -- inferred equivalent call
	end

	return v, nil
end

local function proposalFromFlow(data, isApproved: boolean?, isRejected: boolean?)
	return {
		toolCallId = data.toolCallId,
		callOrder = data.callOrder,
		action = data.action,
		name = data.name,
		description = data.description,
		priceInRobux = data.priceInRobux,
		productId = data.productId,
		imageAssetId = data.imageAssetId,
		isApproved = isApproved,
		isRejected = isRejected,
		isPending = if FFlagBuildExperienceDevProductRecovery then data.isPending else nil,
		hasError = if FFlagBuildExperienceDevProductRecovery then data.resultError ~= nil and not isRejected else nil,
		errorCause = FFlagBuildExperienceDevProductRecovery
			and FFlagBuildExperienceMonetizationFailureCauses
			and data.resultError ~= nil
			and not isRejected
			and (monetizationFailureCauses.classify(data.resultError) or data.canRetry and "rateLimited")
			or nil,

		canRetry = if FFlagBuildExperienceDevProductRecovery then data.canRetry and not isRejected else nil,
	}
end

local function moderationError(data, product)
	if data.action ~= "create" and data.action ~= "update" then
		return nil
	end

	local v, v2

	if FFlagBuildExperienceDevProductModerationReadback then
		v = wasDeveloperProductTextModerated(data.name, product.name)
		v2 = wasDeveloperProductTextModerated(data.description, product.description)
	else
		v = data.name ~= nil and product.name ~= nil and product.name ~= data.name
		v2 = data.description ~= nil
			and data.description ~= ""
			and product.description ~= nil
			and product.description ~= data.description
	end
	if not v and not v2 then
		return nil
	end

	local text
	if FFlagBuildExperienceMonetizationFailureCauses then
		text = monetizationFailureCauses.MESSAGES.moderated
			.. " Do not create another product; product %s already exists. "
			.. "Ask the creator for plainer wording and update this product."
	else
		text = monetizationFailureCauses.MESSAGES.moderated .. " Product %s already exists; do not create another. "
			.. "Ask the creator for plainer wording and update this product."
	end
	return text:format(tostring(product.productId or data.productId or "unknown"))
end

local function createManageDevProductController(player, dict, data, callback, p)
	local v = p or StudioManageDevProductTool
	local manageDevProductStore2 = manageDevProductStore
	local v2
	local manageDevProductRequestInTurnStateSet = {}
	local lastManageDevProductRequestInTurnState

	local function performMutation(data)
		local universeId = data.universeId
		if universeId == nil then
			return nil, monetizationFailureCauses.MESSAGES.noUniverse
		end

		if
			not FFlagBuildExperienceRemoveDevProductPriceCap
			and data.priceInRobux ~= nil
			and (data.priceInRobux < 1 or data.priceInRobux > 100)
		then
			return nil, "Developer-product prices must be between 1 and 100 Robux."
		end

		if data.action == "create" then
			if data.name == nil or data.name == "" or data.priceInRobux == nil then
				return nil, "A name and price are required to create a developer product."
			end
			local imageFile
			if data.imageAssetId ~= nil then
				local text
				imageFile, text = awaitMutation(downloadGeneratedImageAsync(data.imageAssetId))
				if imageFile == nil then
					if FFlagBuildExperienceDevProductRecovery then
						if FFlagBuildExperienceMonetizationFailureCauses then
							local describeImageFailure2 = describeImageFailure(text)
							return
								nil,
								`The product image could not be loaded. No product was created. {describeImageFailure2}`,
								true
						end
						return nil, "The product image could not be loaded. No product was created.", true
					end
					return nil, text
				end
			end
			return awaitMutation(manageDevProductStore2.create(universeId, {
				name = data.name,
				description = data.description,
				priceInRobux = data.priceInRobux,
				imageFile = imageFile,
			}))
		end

		if data.productId == nil then
			return nil, "A productId is required for this action."
		end
		if data.action == "update" then
			return awaitMutation(manageDevProductStore2.update(universeId, data.productId, {
				name = data.name,
				description = data.description,
				priceInRobux = data.priceInRobux,
			}, FFlagBuildExperienceDevProductModerationReadback))
		elseif data.action == "activate" then
			return awaitMutation(manageDevProductStore2.activate(universeId, data.productId))
		elseif data.action == "deactivate" then
			return awaitMutation(manageDevProductStore2.deactivate(universeId, data.productId))
		end
		return nil, ("Unsupported action '%s'."):format(data.action)
	end

	local function clearMutationCard(p) -- 2 equivalent calls inferred from this helper
		data.removeDevProductTool(p.toolCallId)
		data.removeDevProductAction(p.toolCallId)
	end

	local function recoverFailedSubmission(state, p: string?, p2: number?)
		if FFlagBuildExperienceDevProductRecovery and v2 ~= state then
			data.removeDevProductAction(state.toolCallId)
			return
		end

		if
			FFlagBuildExperienceDevProductRecovery
			and FFlagBuildExperienceMonetizationFailureCauses
			and state.attempted
			and toolControllerUtils.isConversationGone(p2)
		then
			state.isPending = false
			state.canRetry = false
			dict[state.toolCallId] = true
			data.markSubmitted(state.toolCallId)
			data.setDevProductTool(proposalFromFlow(state, true, false))
			data.removeDevProductAction(state.toolCallId)
			v2 = nil
			if callback ~= nil then
				callback(p, p2)
			end
			return
		end
		state.submitted = false
		if callback == nil then
			return
		end
		data.setDevProductTool(proposalFromFlow(state, false, false))
		callback(p, p2)
	end

	local function submitResult(data2, content, flag: boolean, p: string?)
		local submitActiveToolResult = player.submitActiveToolResult(content, flag, data2.turnId, data2.referenceId)
		if submitActiveToolResult == nil then
			Debug.log("warn", "manage_developer_product tool_result submit aborted (no active session)", {
				toolCallId = data2.toolCallId,
			})
			recoverFailedSubmission(data2, p, nil)
			return
		end

		local result = awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		if result.status ~= "succeeded" then
			recoverFailedSubmission(data2, p, result.errorCode)
			Debug.log("warn", "manage_developer_product tool_result submit failed", {
				sessionId = data2.sessionId,
				toolCallId = data2.toolCallId,
				turnId = data2.turnId,
				referenceId = data2.referenceId,
				action = data2.action,
				state = Debug.formatRequestState(result),
			})
			return
		end

		dict[data2.toolCallId] = true
		data.markSubmitted(data2.toolCallId)

		data.removeDevProductAction(data2.toolCallId)
		if v2 == data2 then
			v2 = nil
		end
	end

	local function submitApproval(state)
		local product, v3, v4

		if state.attempted then
			product = state.result
			v3 = state.resultError
			v4 = state.resultDetailCode
		else
			state.attempted = true
			local v5
			product, v3, v5, v4 = performMutation(state)
			if product ~= nil and v3 == nil then
				v3 = moderationError(state, product)
				if v3 ~= nil then
					v4 = "name_moderated"
				end
			end
			state.result = product
			state.resultError = v3
			if v3 ~= nil and v4 == nil then
				v4 = detailCodeForFailure(state.action, v3)
			end
			state.resultDetailCode = v4

			if
				FFlagBuildExperienceDevProductRecovery
				and v3 ~= nil
				and v5
				and state.action == "create"
				and v2 == state
			then
				state.attempted = false
				state.submitted = false
				state.isPending = false
				state.canRetry = true
				data.setDevProductTool(proposalFromFlow(state, false, false))
				return
			end
		end
		if FFlagBuildExperienceDevProductRecovery then
			state.isPending = false
			state.canRetry = false
			if data.getOptimisticLocalTools(false).devProductByToolCallId[state.toolCallId] ~= nil then
				data.setDevProductTool(proposalFromFlow(state, true, false))
			end
		end

		local formattedResultContent, v5

		if product ~= nil and v3 == nil then
			formattedResultContent, v5 = v.formatResultContent({
				status = "ok",
				action = state.action,
				product = product,
			})
		else
			formattedResultContent = v.formatResultContent({
				status = "error",
				action = state.action,
				detailCode = v4,
				message = v3 or "The developer product change failed.",
				product = product,
			})
			v5 = true
		end
		submitResult(state, formattedResultContent, v5, nil)
	end

	local function submitRejection(data2, p: string?)
		if data2.attempted then
			data.setDevProductTool(proposalFromFlow(data2, true, false))
			submitApproval(data2)
			return
		end
		local formattedRejectionContent = v.formatRejectionContent(data2.action, p)
		submitResult(data2, formattedRejectionContent, false, p)
	end

	local function onApproveImpl()
		local v = v2
		if v == nil or v.submitted then
			return
		end
		v.submitted = true
		if FFlagBuildExperienceDevProductRecovery then
			v.isPending = true
			v.canRetry = false
		end
		data.setDevProductTool(proposalFromFlow(v, true, false))
		task.spawn(function()
			submitApproval(v)
		end)
	end

	local function onRejectImpl()
		local data2 = v2
		if data2 == nil or data2.submitted then
			return
		end
		data2.submitted = true
		data.setDevProductTool(proposalFromFlow(data2, false, true))
		task.spawn(function()
			submitRejection(data2, nil)
		end)
	end

	local function runListRequest(toolCallId: string, turnId: number?, referenceId: string?, sessionId: string)
		local universeId = player.universeId
		local v3
		local message

		if universeId == nil then
			message = monetizationFailureCauses.MESSAGES.noUniverse
		else
			v3, message = awaitMutation(manageDevProductStore2.list(universeId))
		end

		local formattedResultContent, v4

		if v3 ~= nil then
			formattedResultContent, v4 = v.formatResultContent({
				status = "ok",
				action = "list",
				count = #v3.developerProducts,
				products = v3.developerProducts,
				nextPageToken = v3.nextPageToken,
				truncated = v3.nextPageToken ~= nil,
			})
		else
			formattedResultContent = v.formatResultContent({
				status = "error",
				action = "list",
				detailCode = "list_failed",
				message = message or "Could not list developer products.",
			})
			v4 = true
		end

		local submitActiveToolResult = player.submitActiveToolResult(formattedResultContent, v4, turnId, referenceId)
		manageDevProductRequestInTurnStateSet[toolCallId] = nil
		if submitActiveToolResult == nil then
			dict[toolCallId] = nil
			return
		end
		local result = awaitRequestState(
			submitActiveToolResult.state,
			os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
		)
		if result.status ~= "succeeded" then
			dict[toolCallId] = nil
			if result.status == "pending" then
				submitActiveToolResult.dispose()
			end
			Debug.log("warn", "manage_developer_product list submit failed", {
				sessionId = sessionId,
				toolCallId = toolCallId,
				state = Debug.formatRequestState(result),
			})
		end
	end

	local function clearMutationFlow() -- 1 equivalent call inferred from this helper
		local v = v2
		if v ~= nil then
			clearMutationCard(v) -- inferred equivalent call
		end
		v2 = nil
		lastManageDevProductRequestInTurnState = nil
	end

	local function syncManageDevProductRequests(player2): boolean
		local manageDevProductRequestInTurnState, v3, turnId, referenceId = v.findManageDevProductRequestInTurnState(player2, dict)
		if manageDevProductRequestInTurnState == nil then
			clearMutationFlow() -- inferred equivalent call
			return false
		end

		local manageDevProductInput, v4, v5 = v.parseManageDevProductInput(v3)
		if manageDevProductInput == nil then
			if manageDevProductRequestInTurnStateSet[manageDevProductRequestInTurnState] then
				return true
			end
			manageDevProductRequestInTurnStateSet[manageDevProductRequestInTurnState] = true
			task.spawn(function()
				local hasImageAssetId = v4 == nil
					and FFlagBuildExperienceDevProductRecovery
					and typeof(v3) == "table"
					and typeof(v3.action) == "string"
					and string.lower(v3.action) == "update"
					and v3.imageAssetId ~= nil

				local requestKind = if v.resolveRequestKind ~= nil then v.resolveRequestKind(v3) else nil
				local formattedResultContent = v.formatResultContent({
					status = "error",
					kind = requestKind,
					action = hasImageAssetId and "update" or "unknown",
					detailCode = hasImageAssetId and "unsupported_image_update" or v5 or "invalid_arguments",

					message = hasImageAssetId
						and "Editing an existing developer product's image is not supported. No product was changed. Do not claim the image was updated or create a replacement product."
						or v4
						or "The developer-product request was malformed.",
				})

				local submitActiveToolResult = player.submitActiveToolResult(
					formattedResultContent,
					true,
					turnId,
					referenceId
				)
				manageDevProductRequestInTurnStateSet[manageDevProductRequestInTurnState] = nil
				if submitActiveToolResult == nil then
					return
				end

				local result = awaitRequestState(
					submitActiveToolResult.state,
					os.clock() + chatConstants.CAS_RPC_TIMEOUT_SECONDS
				)
				if result.status == "succeeded" then
					dict[manageDevProductRequestInTurnState] = true
				elseif result.status == "pending" then
					submitActiveToolResult.dispose()
				end
			end)
			return true
		end

		if v.getActionKind(manageDevProductInput.action) == "read" then
			if manageDevProductRequestInTurnStateSet[manageDevProductRequestInTurnState] then
				return true
			end
			dict[manageDevProductRequestInTurnState] = true
			manageDevProductRequestInTurnStateSet[manageDevProductRequestInTurnState] = true
			task.spawn(function()
				runListRequest(manageDevProductRequestInTurnState, turnId, referenceId, player2.sessionId)
			end)
			return true
		end

		if manageDevProductRequestInTurnState ~= lastManageDevProductRequestInTurnState then
			lastManageDevProductRequestInTurnState = manageDevProductRequestInTurnState
			local data2 = {
				sessionId = player2.sessionId,
				toolCallId = manageDevProductRequestInTurnState,
				callOrder = getToolCallOrder(player2, manageDevProductRequestInTurnState),
				turnId = turnId,
				referenceId = referenceId,
				universeId = player.universeId,
				action = manageDevProductInput.action,
				name = manageDevProductInput.name,
				description = manageDevProductInput.description,
				priceInRobux = manageDevProductInput.priceInRobux,
				productId = manageDevProductInput.productId,
				imageAssetId = manageDevProductInput.imageAssetId,
				submitted = false,
				attempted = false,
			}
			v2 = data2
			data.setDevProductTool(proposalFromFlow(data2, false, false))
			data.setDevProductAction(manageDevProductRequestInTurnState, onApproveImpl, onRejectImpl)
			Debug.log("info", "manage_developer_product proposal displayed", {
				toolCallId = manageDevProductRequestInTurnState,
				turnId = turnId,
				referenceId = referenceId,
				action = manageDevProductInput.action,
			})
		end
		return true
	end

	local function trySubmitComposerText(p: string): boolean
		local data2 = v2
		if data2 == nil or data2.submitted then
			return false
		end
		data2.submitted = true
		data.setDevProductTool(proposalFromFlow(data2, false, true))
		task.spawn(function()
			submitRejection(data2, p)
		end)
		return true
	end

	local function stopPending()
		local flag = false
		for k in manageDevProductRequestInTurnStateSet do
			manageDevProductRequestInTurnStateSet[k] = nil
			dict[k] = nil
			flag = true
		end
		local v = v2
		if v ~= nil and not v.submitted then
			v.submitted = true
			clearMutationCard(v) -- inferred equivalent call
			v2 = nil
			lastManageDevProductRequestInTurnState = nil
			flag = true
		end
		return flag
	end

	return {
		syncManageDevProductRequests = syncManageDevProductRequests,
		stopPending = stopPending,
		trySubmitComposerText = trySubmitComposerText,
	}
end

return createManageDevProductController