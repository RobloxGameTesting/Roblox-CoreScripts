local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local getTFAction = require(TrustedContacts.Requests.getTFAction)
local TFActionsEnum = require(script.Parent.TFActionsEnum)
local FFlagTFPassQRCodeSource = require(TrustedContacts.Flags.FFlagTFPassQRCodeSource)

local function useTrustedFriendAction(data)
	local userId = data.userId
	local tokens = data.tokens
	local sentFromQrCode = if FFlagTFPassQRCodeSource then data.sentFromQrCode else nil

	local state, setState = React.useState({
		isLoading = true,
		enum = nil,
	})

	React.useEffect(function()
		getTFAction(userId, {
			friendRequestToken = tokens,
			sentFromQrCode = if FFlagTFPassQRCodeSource then sentFromQrCode else nil,
		}):andThen(function(enum)
			setState({
				isLoading = false,
				enum = enum,
			})
		end)
			:catch(function(_)
				setState({ isLoading = false, enum = nil })
			end)
	end, { userId, tokens, if FFlagTFPassQRCodeSource then sentFromQrCode else nil })

	return state
end

return useTrustedFriendAction