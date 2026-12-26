local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local UrlBuilder = require(parent.UrlBuilder)
local t = require(parent.t)
local Promise = require(parent.Promise)

local GetTransferByIdModel = require(CurrencyTransfers.Models.GetTransferByIdModel)
local HttpRequest = require(CurrencyTransfers.NetworkRequests.HttpRequest)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local function getTransferByIdUrl(transferRequestId: string)
	return urlBuilder.new({
		base = UrlBase.APIS,
		path = `transfer/v1/robux-transfer/transfer/{transferRequestId}`,
	})()
end

local strictInterface = t.strictInterface({ transferRequestId = t.string })

local function getTransferRequestByIdRequest(p, p2, body)
	assert(strictInterface(p))
	local httpRequest
	if body ~= nil then
		httpRequest = HttpRequest.fromNetworkImpl(body)
	else
		httpRequest = HttpRequest.new(p2)
	end

	return httpRequest:get(getTransferByIdUrl(p.transferRequestId))
		:andThen(function(p)
			return GetTransferByIdModel.format(p)
		end)
		:catch(function(err)
			return Promise.reject(err)
		end)
end

return getTransferRequestByIdRequest