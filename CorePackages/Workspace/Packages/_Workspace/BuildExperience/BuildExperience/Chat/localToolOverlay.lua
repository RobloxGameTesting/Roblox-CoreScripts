local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local chatTypes = require(script.Parent.chatTypes)

local function createLocalToolOverlay()
	local signal, fn = Signals.createSignal({
		submittedToolCallIds = {},
		askUserByToolCallId = {},
		planByToolCallId = {},
		devProductByToolCallId = {},
	})
	local signal2, fn2 = Signals.createSignal({
		onAnswerSelectedByToolCallId = {},
		onAnswerConfirmedByToolCallId = {},
		onAnswerBackByToolCallId = {},
		onPlanAcceptedByToolCallId = {},
		onDevProductApprovedByToolCallId = {},
		onDevProductRejectedByToolCallId = {},
	})

	local function updateOptimistic(callback)
		local result = signal(false)
		local clones = {
			submittedToolCallIds = table.clone(result.submittedToolCallIds),
			askUserByToolCallId = table.clone(result.askUserByToolCallId),
			planByToolCallId = table.clone(result.planByToolCallId),
			devProductByToolCallId = table.clone(result.devProductByToolCallId),
		}
		callback(clones)
		fn(clones)
	end

	local function updateActions(callback)
		local result = signal2(false)
		local clones = {
			onAnswerSelectedByToolCallId = table.clone(result.onAnswerSelectedByToolCallId),
			onAnswerConfirmedByToolCallId = table.clone(result.onAnswerConfirmedByToolCallId),
			onAnswerBackByToolCallId = table.clone(result.onAnswerBackByToolCallId),
			onPlanAcceptedByToolCallId = table.clone(result.onPlanAcceptedByToolCallId),
			onDevProductApprovedByToolCallId = table.clone(result.onDevProductApprovedByToolCallId),
			onDevProductRejectedByToolCallId = table.clone(result.onDevProductRejectedByToolCallId),
		}
		callback(clones)
		fn2(clones)
	end

	return {
		getOptimisticLocalTools = signal,
		getLocalToolActions = signal2,
		markSubmitted = function(key)
			updateOptimistic(function(p)
				p.submittedToolCallIds[key] = true
			end)
		end,
		clearSubmitted = function(key)
			updateOptimistic(function(p)
				p.submittedToolCallIds[key] = nil
			end)
		end,
		setAskUserTool = function(askUserTool)
			updateOptimistic(function(p)
				p.askUserByToolCallId[askUserTool.toolCallId] = askUserTool
			end)
		end,
		removeAskUserTool = function(key)
			updateOptimistic(function(p)
				p.askUserByToolCallId[key] = nil
			end)
		end,
		setPlanTool = function(planTool)
			updateOptimistic(function(p)
				p.planByToolCallId[planTool.toolCallId] = planTool
			end)
		end,
		removePlanTool = function(key)
			updateOptimistic(function(p)
				p.planByToolCallId[key] = nil
			end)
		end,
		setAnswerAction = function(key, p, value, p2)
			updateActions(function(data)
				data.onAnswerSelectedByToolCallId[key] = p
				if value ~= nil then
					data.onAnswerConfirmedByToolCallId[key] = value
				else
					data.onAnswerConfirmedByToolCallId[key] = nil
				end
				if p2 ~= nil then
					data.onAnswerBackByToolCallId[key] = p2
				else
					data.onAnswerBackByToolCallId[key] = nil
				end
			end)
		end,
		removeAnswerAction = function(key)
			updateActions(function(data)
				data.onAnswerSelectedByToolCallId[key] = nil
				data.onAnswerConfirmedByToolCallId[key] = nil
				data.onAnswerBackByToolCallId[key] = nil
			end)
		end,
		setPlanAction = function(key, planAction)
			updateActions(function(p)
				p.onPlanAcceptedByToolCallId[key] = planAction
			end)
		end,
		removePlanAction = function(key)
			updateActions(function(p)
				p.onPlanAcceptedByToolCallId[key] = nil
			end)
		end,
		setDevProductTool = function(devProductTool)
			updateOptimistic(function(p)
				p.devProductByToolCallId[devProductTool.toolCallId] = devProductTool
			end)
		end,
		removeDevProductTool = function(key)
			updateOptimistic(function(p)
				p.devProductByToolCallId[key] = nil
			end)
		end,
		setDevProductAction = function(key, p, value)
			updateActions(function(p2)
				p2.onDevProductApprovedByToolCallId[key] = p
				p2.onDevProductRejectedByToolCallId[key] = value
			end)
		end,
		removeDevProductAction = function(key)
			updateActions(function(p)
				p.onDevProductApprovedByToolCallId[key] = nil
				p.onDevProductRejectedByToolCallId[key] = nil
			end)
		end,
	}
end

return createLocalToolOverlay