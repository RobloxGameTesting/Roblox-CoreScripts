local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Dash = require(parent.Dash)

local AbuseSheetFlowTypes = require(script.Parent.AbuseSheetFlowTypes)

local function getInitialState(runId: string, initialEnterTime: number, nodeId: string)
	return {
		runId = runId,
		userId = if LocalPlayer then LocalPlayer.UserId else 0,
		stack = {
			{
				nodeId = nodeId,
				store = {},
				enterTime = initialEnterTime,
			},
		},
		navigationState = "idle",
		submissionState = "idle",
		openTime = initialEnterTime,
	}
end

local function getNewRunId(): string
	return HttpService:GenerateGUID(false)
end

local function selectStore(p)
	local store = {}
	for _, v in p.stack do
		if v.store then
			for k, v2 in v.store do
				store[k] = v2
			end
		end
	end
	return store
end

local function reducer(p, p2)
	local v
	if p2.type == "gotoNode" then
		if not p2.payload or not p2.payload.nodeId then
			error(`gotoNode action requires payload.nodeId, got: {Dash.pretty(p2, { depth = 5 })}`)
		end
		local v2 = {
			nodeId = p2.payload.nodeId,
			store = {},
			enterTime = p2.payload.enterTime,
		}

		local clone = table.clone(p.stack)
		table.insert(clone, v2)

		v = Dash.join(p, {
			navigationState = "idle",
			lastNavigationDirection = "forward",
			stack = clone,
		})
	elseif p2.type == "replaceAndGotoNode" then
		local last = Dash.last(p.stack)
		if not last then
			error("Stack is empty, cannot replace and go to node")
		end
		local stack = Dash.slice(p.stack, 1, #p.stack - 1)
		table.insert(stack, {
			nodeId = p2.payload.nodeId,
			store = last.store,
			enterTime = p2.payload.enterTime,
		})
		v = Dash.join(p, {
			navigationState = "idle",
			lastNavigationDirection = "forward",
			stack = stack,
		})
	elseif p2.type == "goBack" then
		if #p.stack <= 1 then
			warn("Cannot go back from stack with only one or zero items")
			return p
		end
		v = Dash.join(p, {
			lastNavigationDirection = "back",
			stack = Dash.slice(p.stack, 1, #p.stack - 1),
		})
	elseif p2.type == "updateDataAndNavigateNext" then
		local last = Dash.last(p.stack)
		if not last then
			error("Stack is empty, cannot update data")
		end

		if p2.payload.expectedFromNodeId ~= last.nodeId then
			return p
		end
		if p.navigationState ~= "idle" then
			return p
		end
		local joined = Dash.join(last, {
			store = Dash.join(last.store, p2.payload.store),
		})

		local stack = Dash.slice(p.stack, 1, #p.stack - 1)
		table.insert(stack, joined)
		v = Dash.join(p, {
			stack = stack,
			navigationState = "gotoNext",
		})
	elseif p2.type == "navigateFailure" then
		local last = Dash.last(p.stack)
		if not last then
			error("Stack is empty, cannot navigate after failure")
		end
		if p2.payload.expectedFromNodeId ~= last.nodeId then
			return p
		end
		if p.navigationState ~= "idle" then
			return p
		end
		v = Dash.join(p, { navigationState = "gotoFailure" })
	elseif p2.type == "startedSubmission" then
		v = Dash.join(p, { submissionState = "submitting" })
	elseif p2.type == "completedSubmission" then
		v = Dash.join(p, { submissionState = "completed" })
	elseif p2.type == "submissionFailed" then
		v = Dash.join(p, { submissionState = "failed" })
	elseif p2.type == "reset" then
		v = getInitialState(p2.payload.runId, p2.payload.initialEnterTime, p2.payload.startNodeId)
	else
		error("Unknown action type: " .. tostring(p2.type))
	end

	return v
end

return {
	getInitialState = getInitialState,
	getNewRunId = getNewRunId,
	selectStore = selectStore,
	reducer = reducer,
}