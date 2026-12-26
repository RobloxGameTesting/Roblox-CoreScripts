local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")

local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)
local PromptState = require(CurrencyTransfers.Enums.PromptState)

local function applyRobuxTransferFlowIngestStubs(dict, p)
	local v = if p and p.direction ~= nil then p.direction else TransferDirection.Send

	local function stubIfNil(key: string, fn) -- 15 equivalent calls inferred from this helper
		if dict[key] == nil then
			dict[key] = fn
		end
	end

	stubIfNil("getDirection", function() -- inferred equivalent call
		return v
	end)
	stubIfNil("getRecipient", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getRecipientUserId", function() -- inferred equivalent call
		return 0
	end)
	stubIfNil("getSender", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getTransferRequestId", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getSelectedAmount", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getRobuxTransfer", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getTransferOrigination", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("getPromptState", function() -- inferred equivalent call
		return PromptState.Unspecified
	end)
	stubIfNil("getTransferClientSessionId", function() -- inferred equivalent call
		return ""
	end)
	stubIfNil("getBalanceReceivedFromApi", function() -- inferred equivalent call
		return false
	end)
	stubIfNil("getRobuxBalanceAmount", function() -- inferred equivalent call
		return 0
	end)
	stubIfNil("getNetworkImpl", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("triggerOnPromptOptimisticHide", function() -- inferred equivalent call
		return nil
	end)
	stubIfNil("triggerOnPromptDismissCommitted", function() -- inferred equivalent call
		return nil
	end)
end

return applyRobuxTransferFlowIngestStubs