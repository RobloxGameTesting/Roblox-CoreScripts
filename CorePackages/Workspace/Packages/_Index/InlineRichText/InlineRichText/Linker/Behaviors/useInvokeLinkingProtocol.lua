local InlineRichText = script:FindFirstAncestor("InlineRichText")
local RunService = game:GetService("RunService")
local parent = InlineRichText.Parent

local React = require(parent.React)
local LinkingProtocol = require(parent.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local default = LinkingProtocol.LinkingProtocol.default

local result = require(InlineRichText.Logger):new(script.Name)

local Types = require(InlineRichText.Types)
local isStudio = RunService:IsStudio()

local function useInvokeLinkingProtocol(_: nil)
	return React.useCallback(function(p: string)
		default:isURLRegistered(p):andThen(function(flag)
			if flag then
				if isStudio then
					print(`[OnActivated Debug] Detected URL with LinkingProtocol: {p}`)
				end
				if default:isInternalDlicEnabled() then
					local internalDlic = default:createInternalDlic(p, DeepLinkSource.LuaInternal)
					default:detectDeeplinkIntent(internalDlic)
				else
					default:detectURL(p)
				end
			else
				default:openURL(p):catch(function(err)
					result:error("Failed to open URL: ", p, " with error: ", err)
				end)
			end
		end)
	end, {})
end

return useInvokeLinkingProtocol