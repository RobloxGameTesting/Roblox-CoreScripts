local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)
local getTransferRequestByIdRequest = require(CurrencyTransfers.NetworkRequests.getTransferRequestByIdRequest)
local GetTransferByIdModel = require(CurrencyTransfers.Models.GetTransferByIdModel)
local ErrorTransferModel = require(CurrencyTransfers.Models.ErrorTransferModel)
local handleGetError = require(CurrencyTransfers.Actions.handleGetError)

local function getTransfer(data)
	local networkImpl = data.getNetworkImpl()
	local setRobuxTransfer = data.setRobuxTransfer
	local transferRequestId = data.getTransferRequestId(false)

	if not transferRequestId then
		handleGetError(data, nil)
		return
	end

	local v = { transferRequestId = transferRequestId }

	return getTransferRequestByIdRequest(v, nil, networkImpl)
		:andThen(function(p)
			if p and p.transfer then
				setRobuxTransfer(p.transfer)
			else
				handleGetError(data, nil)
			end
		end)
		:catch(function(err)
			if typeof(err) == "table" and err.errorMessage then
				handleGetError(data, err)
			else
				handleGetError(data, nil)
			end
		end)
end

return getTransfer