local AuthCommon = script:FindFirstAncestor("AuthCommon")

local LoginByEmail = require(AuthCommon.Thunks.LoginByEmail)
local LoginByPhone = require(AuthCommon.Thunks.LoginByPhone)
local LoginByUsername = require(AuthCommon.Thunks.LoginByUsername)

local isStringEmail = require(AuthCommon.Utils.isStringEmail)
local isStringPhone = require(AuthCommon.Utils.isStringPhone)

local FFlagEnableCrossDeviceMagicSignIn = require(AuthCommon.Parent.SharedFlags.FFlagEnableCrossDeviceMagicSignIn)

local tenFootInterface = require(AuthCommon.Parent.AppCommonLib).isTenFootInterface()
local v = not tenFootInterface or FFlagEnableCrossDeviceMagicSignIn

return function(p, p2, p3, p4, p5, p6, p7, p8, flag, flag2: boolean?)
	return function(object)
		if isStringEmail(p2) and not flag and v then
			return object:dispatch(
				LoginByEmail(
					p,
					p2,
					p3,
					p4,
					p5,
					p6,
					p7,
					p8,
					flag2
				)
			)
		end
		if isStringPhone(p2) and not flag and v then
			return object:dispatch(
				LoginByPhone(
					p,
					p2,
					p3,
					p4,
					p5,
					p6,
					p7,
					p8,
					flag2
				)
			)
		end
		return object:dispatch(
			LoginByUsername(
				p,
				p2,
				p3,
				p4,
				p5,
				p6,
				p7
			)
		)
	end
end