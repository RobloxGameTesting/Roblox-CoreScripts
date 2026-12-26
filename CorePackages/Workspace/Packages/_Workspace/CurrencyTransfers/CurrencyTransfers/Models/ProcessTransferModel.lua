local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local t = require(parent.t)

local ProcessTransferModel = {}

function ProcessTransferModel.new(p)
	assert(ProcessTransferModel.isValid(p))

	ProcessTransferModel.__index = ProcessTransferModel

	setmetatable(p, ProcessTransferModel)

	return p
end

function ProcessTransferModel.mock(options)
	options = options or {}

	local processTransferModel = ProcessTransferModel.new({
		success = options.success or true,
	})

	return processTransferModel
end

function ProcessTransferModel.format(value)
	local processTransferModel = ProcessTransferModel.new({ success = value.success })

	return processTransferModel
end

ProcessTransferModel.isValid = t.strictInterface({ success = t.boolean })

return ProcessTransferModel