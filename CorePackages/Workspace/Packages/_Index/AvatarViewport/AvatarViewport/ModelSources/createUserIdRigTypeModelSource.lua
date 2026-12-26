local Players = game:GetService("Players")

local Types = require(script.Parent.Parent.Types)
local finishModelSetup = require(script.Parent.finishModelSetup)

local function createUserIdRigTypeModelSource(p, userId)
	return function(p2)
		local number = tonumber(p)
		if not number then
			return nil
		end

		local success, result = pcall(function()
			local humanoidDescription = Players:GetHumanoidDescriptionFromUserIdAsync(number)
			return Players:CreateHumanoidModelFromDescriptionAsync(humanoidDescription, userId)
		end)

		if p2.isCancelled() then
			if success and result then
				result:Destroy()
			end
			return nil
		end

		if not success or not result then
			return nil
		end

		return finishModelSetup(result)
	end
end

return createUserIdRigTypeModelSource