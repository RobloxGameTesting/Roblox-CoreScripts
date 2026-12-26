local common = require(script.Parent.common)
local model = require(script.Parent.model)
local acpSession = require(script.Parent.acpSession)

return {
	RequestFailureKind = table.freeze({
		Timeout = "timeout",
		Transport = "transport",
		Http = "http",
		RpcError = "rpc_error",
		Unknown = "unknown",
	}),
}