local Package = script.Parent.Parent
local LinkingProtocol = require(Package.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local linkingProtocol = LinkingProtocol.LinkingProtocol
local default = linkingProtocol.default

local SharedFlags = require(Package.SharedFlags)
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies

return function(p, flag)
	return pcall(function()
		if flag then
			local internalDlicEnabled = default:isInternalDlicEnabled()
			if internalDlicEnabled then
				local internalDlic = default:createInternalDlic(p, DeepLinkSource.LuaInternal)
				if not isSubjectToDesktopPolicies() then
					game:Shutdown()
				end
				default:isURLRegistered(p):andThen(function(flag)
					if not flag then
						game:Shutdown()
					end
					default:detectDeeplinkIntent(internalDlic)
				end)
			else
				if not isSubjectToDesktopPolicies() then
					game:Shutdown()
				end
				default:isURLRegistered(p):andThen(function(flag)
					if not flag then
						game:Shutdown()
					end
					default:detectURL(p)
				end)
			end
		else
			default:isURLRegistered(p):andThen(function(flag)
				if not flag then
					return
				end

				local internalDlicEnabled = default:isInternalDlicEnabled()
				if internalDlicEnabled then
					local internalDlic = default:createInternalDlic(p, DeepLinkSource.LuaInternal)
					default:detectDeeplinkIntent(internalDlic)
				else
					default:detectURL(p)
				end
			end)
		end
	end)
end