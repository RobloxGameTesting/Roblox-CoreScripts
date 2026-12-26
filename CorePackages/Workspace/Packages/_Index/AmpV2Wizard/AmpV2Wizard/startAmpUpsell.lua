local parent = script.Parent
local Promise = require(parent.Parent.Promise)
local LuauPolyfill = require(parent.Parent.LuauPolyfill)
local Types = require(parent.Types)
local FFlagAmpV2WizardRateLimitedOutcome = require(parent.FFlagAmpV2WizardRateLimitedOutcome)
local FFlagAmpV2WizardTerminalOutcome = require(parent.FFlagAmpV2WizardTerminalOutcome)

local function errorResult() -- 2 equivalent calls inferred from this helper
	return { reason = "Error", flowId = "" }
end
return function(data, data2, callback, flag: boolean)
	return Promise.new(function(resolve)
		local done = false
		local function finish(p, flag: boolean) -- 4 equivalent calls inferred from this helper
			if done then
				return
			end
			done = true
			resolve(p)
			if flag and data.onComplete then
				data.onComplete(p)
			end
		end
		local v = {
			target = data2.target,
			flow = data2.flow,
			surface = data.surface,
			odpEventContext = data.odpEventContext,
			odpEventUniverseId = data.odpEventUniverseId,
			api = data.api,
			registry = data.registry,
			extraProps = if flag then nil else data2.extraProps,
			onEvent = data.onEvent,
			onExit = function(code)
				finish(code, true) -- inferred equivalent call
			end,
		}
		local function open(initialFragment) -- 2 equivalent calls inferred from this helper
			v.initialFragment = initialFragment
			if callback(v) == false then
				finish(errorResult()) -- inferred equivalent call
			end
		end
		if not flag then
			open(nil) -- inferred equivalent call
			return
		end

		local api = data.api or require(parent.FlowApiProvider)
		local registry = data.registry or require(parent.ComponentRegistry).default
		local buildEntrypointRequest = require(parent.buildEntrypointRequest)
		v.api = api
		v.registry = registry
		api.entrypoint(
			buildEntrypointRequest(data2.target, data2.flow, data.surface, registry, data2.extraProps)
		)
			:andThen(function(initialFragment)
				local isError = initialFragment.outcome == "Error"
				if FFlagAmpV2WizardRateLimitedOutcome and initialFragment.outcome == "RateLimited" then
					isError = true
				end
				if (initialFragment.entry == nil or initialFragment.entry == "") and not isError then
					finish({ -- inferred equivalent call
						reason = "Completed",
						flowId = initialFragment.flowId,
						outcome = if FFlagAmpV2WizardTerminalOutcome then initialFragment.outcome else nil,
					})
				else
					open(initialFragment) -- inferred equivalent call
				end
			end)
			:catch(function()
				finish(errorResult()) -- inferred equivalent call
			end)
	end):catch(errorResult)
end