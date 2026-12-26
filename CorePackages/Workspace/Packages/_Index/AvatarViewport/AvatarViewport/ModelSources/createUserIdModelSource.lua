local Players = game:GetService("Players")

local Types = require(script.Parent.Parent.Types)
local finishModelSetup = require(script.Parent.finishModelSetup)

local function createUserIdModelSource(p)
	return function(p2)
		local number = tonumber(p)
		if not number then
			return nil
		end

		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserIdAsync(number)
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

return createUserIdModelSource