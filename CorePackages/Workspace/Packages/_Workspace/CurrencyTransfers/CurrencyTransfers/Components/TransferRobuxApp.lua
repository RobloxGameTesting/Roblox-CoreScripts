local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local TransferRobuxContainer = require(CurrencyTransfers.Components.TransferRobuxContainer)
local TransferContext = require(CurrencyTransfers.Contexts.TransferContext)
local createTransferStore = require(CurrencyTransfers.Stores.createTransferStore)

local function TransferRobuxApp(props)
	return React.createElement(TransferContext.Provider, { value = props.transferStore }, {
		TransferRobuxSheet = React.createElement(TransferRobuxContainer, {}),
	})
end

return TransferRobuxApp