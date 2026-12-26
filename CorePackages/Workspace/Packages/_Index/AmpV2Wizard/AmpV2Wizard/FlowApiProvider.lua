local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Fetch = require(parent.Fetch)
local Promise = require(parent.Promise)

local fetch = Fetch.fetch
local Response = Fetch.Response

local Types = require(AmpV2Wizard.Types)

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "amp-v2-wizard-service/v1/entrypoint",
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "amp-v2-wizard-service/v1/continue",
})

local function postForFragment(p: string, value)
	return Promise.new(function(resolve, reject)
		local result = fetch(p, {
			method = "POST",
			body = HttpService:JSONEncode(value),
			headers = { ["Content-Type"] = "application/json" },
		}):catch(function()
			return Response.error()
		end)
			:expect()

		if not result.ok then
			reject(`Wizard flow request failed with status: {result.status}`)
			return
		end

		local result2 = result:json()
			:catch(function()
				return nil
			end)
			:expect()

		if not result2 then
			reject("Failed to decode wizard flow response as JSON")
			return
		end

		resolve(result2)
	end)
end

local function serializeEntrypoint(data) -- 1 equivalent call inferred from this helper
	return {
		target = data.target,
		flow = data.flow,
		surface = data.surface,
		client = data.client,
		extraProps = data.extraProps,
	}
end

local function serializeContinue(data) -- 1 equivalent call inferred from this helper
	return {
		flowId = data.flowId,
		state = data.state,
		target = data.target,
		rootFlow = data.rootFlow,
		flowInputs = data.flowInputs,
		history = data.history,
		payload = data.payload,
	}
end

local function entrypoint(data)
	return postForFragment(urlBuilder(), serializeEntrypoint(data)) -- inferred equivalent call
end

local function continue(data)
	return postForFragment(urlBuilder2(), serializeContinue(data)) -- inferred equivalent call
end

return {
	entrypoint = entrypoint,
	continue = continue,
}