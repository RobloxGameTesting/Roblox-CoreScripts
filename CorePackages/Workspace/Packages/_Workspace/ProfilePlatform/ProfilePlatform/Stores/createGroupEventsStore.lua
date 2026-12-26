local HttpService = game:GetService("HttpService")

local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Signals = require(parent.Signals)
local HttpStore = require(parent.HttpStore)

local FFlagLuaAppUseAppHttpStore = require(parent.SharedFlags).FFlagLuaAppUseAppHttpStore
local InternalHttpStore = require(parent.InternalHttpStore)

local GraphQLServer = require(ProfilePlatform.Parent.GraphQLServer)

local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/groups/{id}")
local urlBuilder2 = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{eventId}/rsvps")

local FFlagEnableCommunityProfileLoadingSkeletons = require(ProfilePlatform.Flags.FFlagEnableCommunityProfileLoadingSkeletons)

local v = {}

local function createGroupEventsStore(id: number)
	local httpStore = InternalHttpStore.GetHttpStore()
	if FFlagLuaAppUseAppHttpStore then
		local instance = HttpStore.Instance.get()
		if instance then
			httpStore = instance
		end
	end

	local signal, fn = Signals.createSignal(0)

	local v2 = {}
	local signal2, fn2 = Signals.createSignal(v2)
	local function fn3(id, p) -- 2 equivalent calls inferred from this helper
		local clone = table.clone(v2)
		clone[id] = p
		fn2(clone)
		v2 = clone
	end

	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		local text = string.format("GetEvents_%d_%d", id, result)
		local v = {
			Url = urlBuilder({ id = id }),
			Method = "GET",
		}
		return httpStore.fetch(text, v)
	end)

	local v3 = v
	local effect

	return {
		getEvents = Signals.createComputed(function(p)
			local fn = computed(p)
			local result = fn(p)
			local userRsvpStatuses = signal2(p)

			if result.status == "Success" then
				local result2 = {}
				local success, result3 = pcall(HttpService.JSONDecode, HttpService, result.response.Body)
				if success and result3 ~= nil and result3.data ~= nil then
					for k, v in pairs(result3.data) do
						v.universeId = tostring(v.universeId)

						local userRsvpStatus = userRsvpStatuses[v.id]
						if userRsvpStatus ~= nil then
							v.userRsvpStatus = userRsvpStatus
						end

						result2[k] = v
					end
				end

				v3 = result2
				return result2
			end

			if result.status == "Failed" then
				return {}
			end

			return v3
		end),

		isLoading = if FFlagEnableCommunityProfileLoadingSkeletons
			then Signals.createComputed(function(p): boolean
				local fn = computed(p)
				local result = fn(p)
				return result.status == "Fetching"
			end)
			else nil,

		updateRsvpStatus = function(p, rsvpStatus)
			local text = string.format("UpdateEventRsvpStatus_%s_%s", p.id, rsvpStatus)
			local v = {
				Url = urlBuilder2({ eventId = p.id }),
				Method = "POST",
				Body = HttpService:JSONEncode({ rsvpStatus = rsvpStatus }),
				Headers = { ["Content-Type"] = "application/json" },
			}
			local fetched = httpStore.fetch(text, v)

			local entry = v2[p.id]
			fn3(p.id, rsvpStatus) -- inferred equivalent call

			if effect then
				effect()
			end
			effect = Signals.createEffect(function(p2)
				local result = fetched(p2)
				if result.status == "Failed" then
					fn3(p.id, entry) -- inferred equivalent call
				end
			end)

			return fetched
		end,

		refetch = function()
			fn(function(x)
				return x + 1
			end)

			fn2(function(_)
				return {}
			end)
		end,
	}
end

return createGroupEventsStore