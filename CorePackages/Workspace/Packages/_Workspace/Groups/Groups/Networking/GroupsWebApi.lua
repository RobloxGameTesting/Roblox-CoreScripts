local HttpService = game:GetService("HttpService")

local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Signals = require(parent.Signals)
local HttpStore = require(parent.HttpStore)
local Http = require(parent.Http)
local Types = require(Groups.Common.Types)

local FFlagLuaAppUseAppHttpStore = require(parent.SharedFlags).FFlagLuaAppUseAppHttpStore

local InternalHttpStore = require(parent.InternalHttpStore)

local GROUPS_URL = Http.Url.GROUPS_URL

local GroupsWebApi = {}

local function createApiResponse(callback) -- 6 equivalent calls inferred from this helper
	return Signals.createComputed(function(p)
		local result = callback(p)

		if result.status == "Success" then
			local success, result2 = pcall(HttpService.JSONDecode, HttpService, result.response.Body)
			return {
				status = success and "Success" or "Failed",
				data = if success then result2 else nil,
				error = not success and "JSON parse error" or nil,
				statusCode = result.response.StatusCode,
			}
		elseif result.status == "Failed" then
			local response = result.response
			return {
				status = "Failed",
				data = nil,
				error = if response then response.ErrorMessage else "Request failed",
				statusCode = if response then response.StatusCode else nil,
			}
		end

		return { status = "Loading", data = nil, error = nil, statusCode = nil }
	end)
end

function GroupsWebApi.GetUserGroupsWithRoles(p: string)
	local text = "GetUserGroupsWithRoles_" .. p
	local url = string.format("%sv1/users/%s/groups/roles?includeLocked=true", GROUPS_URL, p)

	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch(text, {
		Url = url,
		Method = "GET",
	})

	return createApiResponse(fetched), v -- inferred equivalent call
end

function GroupsWebApi.GetPrimaryGroupRole(p: string)
	local text = "GetPrimaryGroupRole_" .. p
	local url = string.format("%sv1/users/%s/groups/primary/role", GROUPS_URL, p)

	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch(text, {
		Url = url,
		Method = "GET",
	})

	return createApiResponse(fetched), v -- inferred equivalent call
end

function GroupsWebApi.GetGroupPolicies(groupIds)
	local clone = table.clone(groupIds)
	table.sort(clone)
	local text = "GetGroupPolicies_" .. table.concat(clone, "_")

	local url = string.format("%sv1/groups/policies", GROUPS_URL)
	local body = HttpService:JSONEncode({ groupIds = groupIds })

	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch(text, {
		Url = url,
		Method = "POST",
		Body = body,
		Headers = { ["Content-Type"] = "application/json" },
	})

	return createApiResponse(fetched), v -- inferred equivalent call
end

function GroupsWebApi.GetGroupsMetadata()
	local url = string.format("%sv1/groups/metadata", GROUPS_URL)

	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch("GetGroupsMetadata", {
		Url = url,
		Method = "GET",
	})

	return createApiResponse(fetched), v -- inferred equivalent call
end

function GroupsWebApi.GetGroupRoles(p: string)
	local text = "GetGroupRoles_" .. p
	local url = string.format("%sv1/groups/%s/roles", GROUPS_URL, p)

	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch(text, {
		Url = url,
		Method = "GET",
	})

	return createApiResponse(fetched), v -- inferred equivalent call
end

local function fetchGet(text: string, url: string)
	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		httpStore = HttpStore.Instance.get()
	end
	local fetched, v = httpStore.fetch(text, {
		Url = url,
		Method = "GET",
	})
	return createApiResponse(fetched), v -- inferred equivalent call
end

function GroupsWebApi.GetGroupMembers(p: string, value: string?, value2: number?)
	local v = value2 or 100
	local text = "GetGroupMembers_" .. p .. "_" .. (value or "") .. "_" .. tostring(v)
	local text2 = string.format("%sv2/groups/%s/users?sortOrder=Asc&limit=%d", GROUPS_URL, p, v)
	if value then
		text2 ..= "&cursor=" .. HttpService:UrlEncode(value)
	end
	return fetchGet(text, text2)
end

function GroupsWebApi.GetGroupRoleMembers(p: string, p2: number, value: string?, value2: number?)
	local v = value2 or 100
	local text = "GetGroupRoleMembers_" .. p .. "_" .. tostring(p2) .. "_" .. (value or "") .. "_" .. tostring(v)
	local text2 = string.format(
		"%sv2/groups/%s/users?roleSetId=%d&sortOrder=Asc&limit=%d",
		GROUPS_URL,
		p,
		p2,
		v
	)
	if value then
		text2 ..= "&cursor=" .. HttpService:UrlEncode(value)
	end
	return fetchGet(text, text2)
end

return GroupsWebApi