local AuthenticationStatus = script:FindFirstAncestor("AuthenticationStatus")
local parent = AuthenticationStatus.Parent

local Signals = require(parent.Signals)
local createAuthenticationStatusStore = require(script.createAuthenticationStatusStore)

return Signals.createComputed(createAuthenticationStatusStore)