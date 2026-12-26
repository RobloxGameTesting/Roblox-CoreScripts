local AppStorageService = game:GetService("AppStorageService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local function getCurrentUser(): string -- 1 equivalent call inferred from this helper
	if Players.LocalPlayer and Players.LocalPlayer.UserId > 0 then
		return tostring(Players.LocalPlayer.UserId)
	end
	return "0"
end

local function getUserKey(userId): string -- 2 equivalent calls inferred from this helper
	return "u_" .. tostring(userId or "0")
end

local function getValuesForAllUsers(p)
	local item = AppStorageService:GetItem(p)
	local success, result = pcall(function()
		return HttpService:JSONDecode(item)
	end)
	if success and type(result) == "table" then
		return result
	end
	return { default = item }
end

local function setValuesForAllUsers(p, values) -- 1 equivalent call inferred from this helper
	local json = HttpService:JSONEncode(values)
	AppStorageService:SetItem(p, json)
end

local UserLocalStore = {}
UserLocalStore.__index = UserLocalStore

function UserLocalStore.new(userId)
	if not userId then
		userId = getCurrentUser() -- inferred equivalent call
	end

	local self = { userId = tostring(userId) }
	setmetatable(self, UserLocalStore)
	return self
end

function UserLocalStore:GetItem(p)
	local values = getValuesForAllUsers(p)
	local userKey = getUserKey(self.userId) -- inferred equivalent call
	local item = values[userKey]
	if item == nil then
		item = values.default
	end
	return item
end

function UserLocalStore:SetItem(p, p2)
	local values = getValuesForAllUsers(p)
	values[getUserKey(self.userId)] = p2 -- inferred equivalent call

	setValuesForAllUsers(p, values) -- inferred equivalent call
end

function UserLocalStore:Flush()
	AppStorageService:Flush()
end

UserLocalStore.getItem = UserLocalStore.GetItem
UserLocalStore.setItem = UserLocalStore.SetItem
UserLocalStore.flush = UserLocalStore.Flush

return UserLocalStore