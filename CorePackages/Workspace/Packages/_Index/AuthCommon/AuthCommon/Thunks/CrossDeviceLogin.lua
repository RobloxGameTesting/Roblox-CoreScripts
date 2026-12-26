local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local PostEnterLoginCode = require(AuthCommon.Http.Requests.PostEnterLoginCode)
local PostConfirmLoginCode = require(AuthCommon.Http.Requests.PostConfirmLoginCode)
local PostCreateLoginCode = require(AuthCommon.Http.Requests.PostCreateLoginCode)
local PostLoginCodeStatus = require(AuthCommon.Http.Requests.PostLoginCodeStatus)
local PostCancelLoginCode = require(AuthCommon.Http.Requests.PostCancelLoginCode)

local GetFFlagEnableCrossDeviceLoginUsingQRCodes = require(parent.SharedFlags).GetFFlagEnableCrossDeviceLoginUsingQRCodes
local FFlagEnableCrossDeviceApproverDialog = require(AuthCommon.Flags.FFlagEnableCrossDeviceApproverDialog)

local CrossDeviceLogin = {}

function CrossDeviceLogin.EnterCode(a, b)
	return function(_)
		return PostEnterLoginCode(a, b):andThen(function(p)
			if p and p.responseBody then
				local v = {
					DeviceInfo = string.format(
						"%s\n%s",
						p.responseBody.deviceInfo or "",
						p.responseBody.location or ""
					),
				}
				if FFlagEnableCrossDeviceApproverDialog then
					v.Location = p.responseBody.location or ""
					v.MapImagePath = p.responseBody.mapImagePath or ""
				end
				return v
			end
			return nil
		end)
	end
end

function CrossDeviceLogin.FetchDeviceCode(p)
	return function(_)
		return PostCreateLoginCode(p):andThen(function(p)
			local responseBody = p and p.responseBody
			if responseBody then
				return {
					DeviceCode = responseBody.code,
					PrivateKey = responseBody.privateKey,
					QrCodePath = if GetFFlagEnableCrossDeviceLoginUsingQRCodes() then responseBody.imagePath else nil,
				}
			end
			return nil
		end)
	end
end

function CrossDeviceLogin.GetLoginStatus(p, p2, p3)
	return function(_)
		return PostLoginCodeStatus(p, p2, p3):andThen(function(p)
			local responseBody = p and p.responseBody
			if responseBody then
				return {
					Status = responseBody.status,
					AccountName = responseBody.accountName,
					AccountPictureUrl = responseBody.accountPictureUrl,
					ExpirationTime = responseBody.expirationTime,
				}
			end
			return nil
		end)
	end
end

function CrossDeviceLogin.OpenLoginCodePrompt(player)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.CrossDeviceCodePrompt, player))
	end
end

function CrossDeviceLogin.ConfirmDeviceAccess(a, b)
	return function(_)
		return PostConfirmLoginCode(a, b)
	end
end

function CrossDeviceLogin.CancelLoginCode(a, b)
	return function(_)
		return PostCancelLoginCode(a, b)
	end
end

function CrossDeviceLogin.OpenConfirmationOverlay(loginSuccess, closeCallback, retryCallback, deviceString)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.CrossDeviceLoginConfirmation, {
			loginSuccess = loginSuccess,
			closeCallback = closeCallback,
			retryCallback = retryCallback,
			deviceString = deviceString,
		}))
	end
end

return CrossDeviceLogin