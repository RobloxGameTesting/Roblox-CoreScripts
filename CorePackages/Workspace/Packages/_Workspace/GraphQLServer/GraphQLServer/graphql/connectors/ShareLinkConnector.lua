local HttpService = game:GetService("HttpService")
local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local UrlBuilder = require(parent.UrlBuilder)
local Promise = require(parent.Promise)
local Fetch = require(parent.Fetch)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local GraphQLError = require(parent.GraphQL).GraphQLError
local fetch = Fetch.fetch

local Response = Fetch.Response
local generatedTypes = require(script.Parent.Parent.generatedTypes)

local urlBuilder2 = urlBuilder.new({
	base = UrlBase.APIS,
	path = "sharelinks/v1/get-or-create-link",
})

local result = urlBuilder2()

local function fetchShareLink(p, p2)
	local fn = p2 or fetch
	local data = HttpService:JSONEncode(p.data)

	local body = HttpService:JSONEncode({
		linkType = p.linkType,
		data = data,
	})
	return Promise.new(function(resolve, reject)
		local result2 = fn(result, {
			body = body,
			method = "POST",
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}):catch(function(err)
			local result = Response.error()
			result.statusText = err.message
			return result
		end)
			:expect()

		if not result2.ok then
			print(result2.statusText .. " " .. result2.status)
			reject(
				GraphQLError.new(
					result2.statusText,
					nil,
					nil,
					nil,
					nil,
					{ extensions = { status = result2.status, statusText = result2.statusText } }
				)
			)
			return
		end

		local result3 = result2:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject(GraphQLError.new(`Failed to decode HTTP response as JSON for share link matching type: {type}`))
			return
		end

		resolve(result3)
	end)
end

return { fetchShareLink = fetchShareLink }