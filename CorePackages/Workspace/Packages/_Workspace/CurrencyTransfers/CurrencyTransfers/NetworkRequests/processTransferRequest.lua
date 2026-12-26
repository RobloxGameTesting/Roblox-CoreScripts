local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local UrlBuilder = require(parent.UrlBuilder)
local t = require(parent.t)
local Promise = require(parent.Promise)

local ProcessTransferModel = require(CurrencyTransfers.Models.ProcessTransferModel)
local HttpRequest = require(CurrencyTransfers.NetworkRequests.HttpRequest)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local function processTransferUrl(transferRequestId: string) -- 1 equivalent call inferred from this helper
	return urlBuilder.new({
		base = UrlBase.APIS,
		path = `transfer/v1/robux-transfer/process-transfer/{transferRequestId}`,
	})()
end

local strictInterface = t.strictInterface({
	transferRequestId = t.string,
	robuxAmount = t.number,
})

local function processTransferRequest(p, p2, body)
	assert(strictInterface(p))
	local httpRequest
	if body ~= nil then
		httpRequest = HttpRequest.fromNetworkImpl(body)
	else
		httpRequest = HttpRequest.new(p2)
	end

	return httpRequest:post(processTransferUrl(p.transferRequestId), { -- inferred equivalent call
		robuxAmount = p.robuxAmount,
	}):andThen(function(p)
		return ProcessTransferModel.format(p)
	end)
		:catch(function(err)
			return Promise.reject(err)
		end)
end

return processTransferRequest