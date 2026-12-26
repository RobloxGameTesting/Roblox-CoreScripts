local PolicyService = game:GetService("PolicyService")
local Players = game:GetService("Players")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local Promise = require(parent2.Promise)

local Logger = require(parent.Logger)

return function(options)
	options = options or {}
	options.PolicyService = options.PolicyService or PolicyService
	options.PlayersService = options.PlayersService or Players

	assert(options.PolicyService, "expected dependencies.PolicyService")
	assert(options.PlayersService, "expected dependencies.PlayersService")

	local policyService = options.PolicyService
	local playersService = options.PlayersService

	return function()
		return {
			read = function()
				return nil
			end,

			onPolicyChanged = function(onEvent)
				local bindableEvent = Instance.new("BindableEvent")

				local eventConnection = bindableEvent.Event:Connect(onEvent)

				Promise.new(function(resolve, reject)
					local localPlayer = playersService.LocalPlayer
					if localPlayer then
						local success, result = pcall(function()
							return policyService:GetPolicyInfoForPlayerAsync(localPlayer)
						end)
						if success then
							if result then
								resolve(result)
							else
								reject("GetPolicyInfoForPlayerAsync return nil value")
							end
						else
							reject("GetPolicyInfoForPlayerAsync had an error when calling")
						end
					else
						reject("LocalPlayer not found")
					end
				end)
					:andThen(function(p)
						bindableEvent:Fire(p)
					end)
					:catch(function(err)
						Logger:warning("Could not fetch from PolicyService due to error: {}", err)
					end)

				return eventConnection
			end,
		}
	end
end