game:DefineFastInt("LuaAppCredentialsProtocolAvailableTimeout", 2)

return function()
	local luaAppCredentialsProtocolAvailableTimeout = game:GetFastInt("LuaAppCredentialsProtocolAvailableTimeout")
	if luaAppCredentialsProtocolAvailableTimeout <= 0 then
		return 2
	end
	return luaAppCredentialsProtocolAvailableTimeout
end