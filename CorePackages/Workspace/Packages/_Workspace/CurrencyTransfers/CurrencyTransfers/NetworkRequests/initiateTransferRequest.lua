local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local UrlBuilder = require(parent.UrlBuilder)
local t = require(parent.t)
local Promise = require(parent.Promise)

local InitiateTransferModel = require(CurrencyTransfers.Models.InitiateTransferModel)
local HttpRequest = require(CurrencyTransfers.NetworkRequests.HttpRequest)
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local result = urlBuilder.new({
	base = UrlBase.APIS,
	path = "transfer/v1/robux-transfer/initiate-transfer",
})()

local strictInterface = t.strictInterface({
	recipientId = t.number,
	transferOrigination = t.optional(t.string),
})

local function initiateTransferRequest(p, p2, body)
	assert(strictInterface(p))
	local httpRequest
	if body ~= nil then
		httpRequest = HttpRequest.fromNetworkImpl(body)
	else
		httpRequest = HttpRequest.new(p2)
	end

	local transferOrigination = p.transferOrigination or TransferOrigination.Unknown
	local transferOrigin = TransferOrigination.toEnumInteger[transferOrigination]
		or TransferOrigination.toEnumInteger[TransferOrigination.Unknown]
	local v = {
		recipientId = p.recipientId,
		transferOrigin = transferOrigin,
	}

	return httpRequest:post(result, v)
		:andThen(function(p)
			return InitiateTransferModel.format(p)
		end)
		:catch(function(err)
			return Promise.reject(err)
		end)
end

return initiateTransferRequest