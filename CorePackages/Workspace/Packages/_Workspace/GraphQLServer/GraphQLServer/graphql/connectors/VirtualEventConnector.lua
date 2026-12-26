local GraphQLServer = script:FindFirstAncestor("GraphQLServer")

local HttpService = game:GetService("HttpService")

local LuauPolyfill = require(GraphQLServer.Parent.LuauPolyfill)

local generatedTypes = require(GraphQLServer.graphql.generatedTypes)

local Promise = require(GraphQLServer.Parent.Promise)
local GraphQLError = require(GraphQLServer.Parent.GraphQL).GraphQLError
local Fetch = require(GraphQLServer.Parent.Fetch)
local fetch = Fetch.fetch

local Response = Fetch.Response
local UrlBuilder = require(GraphQLServer.Parent.UrlBuilder).UrlBuilder

local VirtualEventConnector = {}

local urlBuilder = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{id}")
local urlBuilder2 = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{id}/rsvps")
local urlBuilder3 = UrlBuilder.fromString("apis:virtual-events/v1/virtual-events/{id}/rsvps/counters")
local urlBuilder4 = UrlBuilder.fromString(
	"apis:virtual-events/v1/universes/{id}/virtual-events?cursor={cursor}&limit={limit}&fromUtc={fromUtc}"
)
local urlBuilder5 = UrlBuilder.fromString("apis:virtual-events/v1/notifications/modal-history")
local urlBuilder6 = UrlBuilder.fromString("apis:virtual-events/v1/notifications/preferences")

function VirtualEventConnector.findVirtualEventById(id: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder({ id = id })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to find VirtualEvent matching id: %s.", id)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for VirtualEvent matching id: %s.",
						id
					)
				)
			)
			return
		end

		resolve(result3)
	end)
end

function VirtualEventConnector.findVirtualEventsByUniverseId(id: number, data, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder4({
			id = id,
			cursor = if data and data.cursor then data.cursor else "",
			limit = if data and data.limit then data.limit else 25,
			fromUtc = if data and data.fromUtc then data.fromUtc else "",
		})

		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new(string.format("Failed to find experience matching universeId: %i", id)))
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for experience matching universeId: %i",
						id
					)
				)
			)
			return
		end

		local v = {
			cursor = result3.nextPageCursor,
			virtualEvents = result3.data,
		}

		resolve(v)
	end)
end

function VirtualEventConnector.findRsvpsByVirtualEventId(id: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2({ id = id })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(
				GraphQLError.new(string.format("Failed to find RSVPs matching VirtualEvent id: %s.", id))
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for RSVPs matching VirtualEvent id: %s.",
						id
					)
				)
			)
			return
		end

		resolve(result3.data)
	end)
end

function VirtualEventConnector.findRsvpCountersByVirtualEventId(id: string, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder3({ id = id })
		local result2 = fn(result, { method = "GET" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(
				GraphQLError.new(
					string.format("Failed to find RSVP counters matching VirtualEvent id: %s.", id)
				)
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for RSVP counters matching VirtualEvent id: %s.",
						id
					)
				)
			)
			return
		end

		resolve(result3.counters)
	end)
end

function VirtualEventConnector.updateRsvpStatus(id: string, rsvpStatus, p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder2({ id = id })
		local result2 = fn(result, {
			method = "POST",
			body = HttpService:JSONEncode({ rsvpStatus = rsvpStatus }),
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(
				GraphQLError.new(
					string.format("Failed to set RSVP status matching VirtualEvent id: %s.", id)
				)
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result3 then
			reject(
				GraphQLError.new(
					string.format(
						"Failed to decode HTTP response as JSON for RSVP status matching VirtualEvent id: %s.",
						id
					)
				)
			)
			return
		end

		local v = {
			shouldSeeNotificationsUpsellModal = result3.shouldSeeNotificationsUpsellModal,
			virtualEvent = {
				id = id,
				userRsvpStatus = result3.rsvpStatus,
			},
		}

		resolve(v)
	end)
end

function VirtualEventConnector.neverShowNotificationModalAgain(p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder5()
		local result2 = fn(result, { method = "POST" }):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new("Failed to update modal history"))
			return
		end

		resolve(true)
	end)
end

function VirtualEventConnector.enablePushNotifications(p)
	local fn = p or fetch
	return Promise.new(function(resolve, reject)
		local result = urlBuilder6()

		local result2 = fn(result, {
			method = "POST",
			body = HttpService:JSONEncode({ isEnabled = true }),
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result2.ok then
			reject(GraphQLError.new("Failed to update notification preferences"))
			return
		end

		resolve(true)
	end)
end

return VirtualEventConnector