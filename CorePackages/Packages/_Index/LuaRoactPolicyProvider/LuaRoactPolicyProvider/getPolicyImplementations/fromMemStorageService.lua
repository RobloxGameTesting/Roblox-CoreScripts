local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")
local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("FFlagLogFirstGuacRead", false)
local defineFastFlag2 = game:DefineFastFlag("FFlagLogAllGuacRead", false)
local defineFastFlag3 = game:DefineFastFlag("CacheReadParsePolicy", false)
local defineFastFlag4 = game:DefineFastFlag("FixPolicyStalePlayerUpdates", false)
local defineFastFlag5 = game:DefineFastFlag("ClearPolicyOnLogout", false)

local default
if defineFastFlag then
	local CorePackages = game:GetService("CorePackages")
	default = require(CorePackages.Workspace.Packages.LoggingProtocol).default
end

return function(options)
	options = options or {}
	options.HttpService = options.HttpService or HttpService
	options.MemStorageService = options.MemStorageService or MemStorageService
	options.PlayersService = options.PlayersService or Players

	assert(options.HttpService, "expected dependencies.HttpService")
	assert(options.MemStorageService, "expected dependencies.MemStorageService")
	assert(options.PlayersService, "expected dependencies.PlayersService")

	local httpService = options.HttpService
	local memStorageService = options.MemStorageService
	local playersService = options.PlayersService
	local flag = false

	return function(p)
		assert(p, "expected behavior")

		local function getStoreKey() -- 3 equivalent calls inferred from this helper
			local userId = -1
			local localPlayer = playersService.LocalPlayer
			if localPlayer and localPlayer.UserId > 0 then
				userId = localPlayer.UserId
			end
			return "GUAC:" .. userId .. ":" .. p
		end

		local text = "GUAC:" .. -1 .. ":" .. p

		local v
		local connection
		local v2
		local v3

		local bindableEvent = Instance.new("BindableEvent")

		local function onPolicyUpdated(json)
			if json ~= v2 and json and #json > 0 then
				local success, result = pcall(function()
					return httpService:JSONDecode(json)
				end)
				if success then
					v2 = json
					v3 = result
					bindableEvent:Fire(result)
				end
			end
		end

		if defineFastFlag3 then
			local userIdChangedConnection
			local function invalidateForKeyChange()
				local v4 = if defineFastFlag5 then v else nil
				v3 = nil
				v2 = nil

				if connection then
					connection:Disconnect()
					connection = nil
					local storeKey = getStoreKey() -- inferred equivalent call
					if defineFastFlag5 and v4 and v4 ~= storeKey and storeKey == text then
						memStorageService:RemoveItem(storeKey)
					end

					v = storeKey
					connection = memStorageService:BindAndFire(storeKey, onPolicyUpdated)
				else
					v = nil
				end
			end
			local function localPlayerChanged()
				if userIdChangedConnection then
					userIdChangedConnection:Disconnect()
					userIdChangedConnection = nil
				end
				if playersService.LocalPlayer then
					userIdChangedConnection = playersService.LocalPlayer
						:GetPropertyChangedSignal("UserId")
						:Connect(function()
							if defineFastFlag4 then
								invalidateForKeyChange()
							else
								v3 = nil
							end
						end)
				end
				if defineFastFlag4 then
					invalidateForKeyChange()
				else
					v3 = nil
				end
			end
			playersService:GetPropertyChangedSignal("LocalPlayer"):Connect(localPlayerChanged)
			localPlayerChanged()
		end

		return {
			read = function()
				if defineFastFlag3 and v3 then
					return v3
				end
				local storeKey = getStoreKey() -- inferred equivalent call
				local item = memStorageService:GetItem(storeKey)
				if item and #item > 0 then
					local success, result = pcall(function()
						return httpService:JSONDecode(item)
					end)
					if success then
						if defineFastFlag2 then
							default:logEvent("lua_policy_read_success")
						elseif defineFastFlag and not flag then
							default:logEvent("lua_policy_read_success")
							flag = true
						end

						v3 = result
						v2 = item
						return result
					end
				end

				return nil
			end,

			onPolicyChanged = function(onEvent)
				local storeKey = getStoreKey() -- inferred equivalent call
				local eventConnection = bindableEvent.Event:Connect(onEvent)

				if connection and v == storeKey then
					if v3 then
						onEvent(v3)
					end
				else
					if connection then
						connection:Disconnect()
					end
					v = storeKey
					connection = memStorageService:BindAndFire(storeKey, onPolicyUpdated)
				end

				return eventConnection
			end,
		}
	end
end