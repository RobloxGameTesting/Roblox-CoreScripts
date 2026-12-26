game:DefineFastInt("LuaAppCredentialsProtocolTimeout", 20)

return function()
	local luaAppCredentialsProtocolTimeout = game:GetFastInt("LuaAppCredentialsProtocolTimeout")
	if luaAppCredentialsProtocolTimeout <= 20 then
		return 20
	end
	return luaAppCredentialsProtocolTimeout
end