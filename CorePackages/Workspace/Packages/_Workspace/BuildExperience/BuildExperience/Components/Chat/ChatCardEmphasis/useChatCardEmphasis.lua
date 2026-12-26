local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ChatCardEmphasisContext = require(script.Parent.ChatCardEmphasisContext)
local ChatCardEmphasisPositionContext = require(script.Parent.ChatCardEmphasisPositionContext)

local function useChatCardEmphasis(p: number?, value: number?)
	local chatCardEmphasis = React.useContext(ChatCardEmphasisContext)
	local result = React.useMemo(function()
		return {}
	end, {})
	local chatCardEmphasisPosition = React.useContext(ChatCardEmphasisPositionContext)

	React.useLayoutEffect(function()
		if chatCardEmphasis == nil or p == nil then
			return nil
		end
		chatCardEmphasis.register(result, p, value or 0, chatCardEmphasisPosition)
		return function()
			chatCardEmphasis.unregister(result)
		end
	end, { chatCardEmphasis, result, p, value, chatCardEmphasisPosition })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return chatCardEmphasis ~= nil and chatCardEmphasis.getEmphasizedKey(p) == result
		end)
	end, { chatCardEmphasis, result })
	local signalState = SignalsReact.useSignalState(computed)

	return if chatCardEmphasis ~= nil then signalState else nil
end

return useChatCardEmphasis