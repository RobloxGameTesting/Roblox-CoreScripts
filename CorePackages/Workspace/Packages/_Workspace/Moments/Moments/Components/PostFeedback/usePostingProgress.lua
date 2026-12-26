local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local RunService = game:GetService("RunService")

local React = require(parent.React)

local estimatePostingProgress = require(Moments.Components.PostFeedback.estimatePostingProgress)

game:DefineFastInt("MomentsPostingProgressSeconds", 100)
game:DefineFastInt("MomentsPostingProgressTargetPercent", 90)

local function getPercent(value: number?) -- 3 equivalent calls inferred from this helper
	if value == nil then
		return 0
	end
	local momentsPostingProgressSeconds = game:GetFastInt("MomentsPostingProgressSeconds")
	local v = game:GetFastInt("MomentsPostingProgressTargetPercent") / 100
	return estimatePostingProgress(os.clock(), value, momentsPostingProgressSeconds, v) * 100
end

local function usePostingProgress(p: number?)
	local state, setState = React.useBinding(getPercent(p)) -- inferred equivalent call

	React.useEffect(function()
		if p == nil then
			return nil
		end
		setState(getPercent(p)) -- inferred equivalent call
		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			setState(getPercent(p)) -- inferred equivalent call
		end)
		return function()
			heartbeatConnection:Disconnect()
		end
	end, { p })

	return if p ~= nil then state else nil
end

return usePostingProgress