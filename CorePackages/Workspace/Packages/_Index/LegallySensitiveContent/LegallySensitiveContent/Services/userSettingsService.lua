local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)
local Promise = dependencies.Promise
local UrlBuilder = dependencies.UrlBuilder
local UrlBase = dependencies.UrlBase
local Fetch = dependencies.Fetch
local fetch = Fetch.fetch
local Response = Fetch.Response
local UserSetting = require(Package.Enums.UserSetting)

local FFlagLuaAppSduiUpdateUserSettingsAction = require(parent.SharedFlags).FFlagLuaAppSduiUpdateUserSettingsAction

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "user-settings-api/v1/user-settings",
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "user-settings-api/v2/user-settings",
})

local function updateUserSetting(key: string, value, rbxauditdata: string)
	local result = urlBuilder()
	return Promise.new(function(resolve, reject)
		local success, result2 = pcall(function()
			return fetch(result, {
				method = "POST",
				body = HttpService:JSONEncode({ [key] = value }),
				headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
					["rbx-audit-data"] = rbxauditdata,
				},
			}):catch(function(_)
				return Response.error()
			end)
				:expect()
		end)

		if not success then
			reject("Failed to make request: " .. tostring(result2))
			return
		end

		if not result2.ok then
			local text = string.format(
				"Got update user setting HTTP Response: %d - %s",
				result2.status,
				result2.statusText
			)
			reject(text)
			return
		end

		resolve()
	end)
end

local function updateUserSettings(value, rbxauditdata: string?)
	for k, _ in value do
		if not UserSetting[k] then
			return Promise.reject(`Invalid setting name: {k}`)
		end
	end

	local result = urlBuilder()
	return Promise.new(function(resolve, reject)
		local success, result2 = pcall(function()
			return fetch(result, {
				method = "POST",
				body = HttpService:JSONEncode(value),
				headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
					["rbx-audit-data"] = rbxauditdata,
				},
			}):catch(function(_)
				return Response.error()
			end)
				:expect()
		end)
		if not success or not result2 then
			reject(`Failed to make request: {result2}`)
			return
		end
		if not result2.ok then
			local text = `Got update user setting HTTP Response: {result2.status} - {result2.statusText}`
			reject(text)
			return
		end

		resolve(result2)
	end)
end

local function updateUserSettingV2(key: string, value, rbxauditdata: string)
	if not UserSetting[key] then
		local v = { message = `Invalid setting name: {key}` }
		return Promise.reject(v)
	end

	local result = urlBuilder2()
	return Promise.new(function(resolve, reject)
		local success, result2 = pcall(function()
			return fetch(result, {
				method = "POST",
				body = HttpService:JSONEncode({ [key] = value }),
				headers = {
					["Content-Type"] = "application/json",
					Accept = "application/json",
					["rbx-audit-data"] = rbxauditdata,
				},
			}):catch(function()
				return Response.error()
			end)
				:expect()
		end)
		if not success or not result2 then
			local v = { message = `Failed to make request: {result2}` }
			reject(v)
			return
		end
		if not result2.ok then
			local v = {
				statusCode = result2.status,
				message = `Got update user setting HTTP Response: {result2.status} - {result2.statusText}`,
			}
			reject(v)
			return
		end

		resolve()
	end)
end

return {
	updateUserSetting = updateUserSetting,
	updateUserSettings = if FFlagLuaAppSduiUpdateUserSettingsAction then updateUserSettings else nil,
	updateUserSettingV2 = updateUserSettingV2,
}