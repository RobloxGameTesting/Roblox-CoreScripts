local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local TransferContext = require(CurrencyTransfers.Contexts.TransferContext)
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)

local function useTransferStore()
	local transfer = React.useContext(TransferContext)
	if transfer == nil then
		error("useTransferStore must be used within a TransferContext")
	end
	return transfer
end

return useTransferStore