local RunService = game:GetService("RunService")

local checkApplyDefaultClothing = require(script.Parent.checkApplyDefaultClothing)

local function pumpScheduler() -- 1 equivalent call inferred from this helper
	if RunService:IsRunning() then
		task.wait()
	else
		wait(0)
	end
end

local function applyDefaultClothing(p, p2: number?)
	local duration = if p2 ~= nil then p2 else 8
	local done = false
	local success = false
	local result
	task.spawn(function()
		success, result = pcall(checkApplyDefaultClothing, p)
		done = true
	end)

	local startTime = os.clock()
	while not done and os.clock() - startTime < duration do
		pumpScheduler() -- inferred equivalent call
	end

	if not done then
		warn("applyDefaultClothing: timed out")
		return p
	end
	if not success then
		warn(`applyDefaultClothing: {result}`)
		return p
	end
	if typeof(result) == "Instance" and result:IsA("HumanoidDescription") then
		return result
	end
	return p
end

return applyDefaultClothing