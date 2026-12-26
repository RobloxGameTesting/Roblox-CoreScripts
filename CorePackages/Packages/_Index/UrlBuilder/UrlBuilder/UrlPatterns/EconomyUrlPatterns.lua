return function(p)
	return {
		paymentsGateway = {
			getUpsellProduct = p.fromString("apis:payments-gateway/v1/products/get-upsell-product"),
			preparePayment = p.fromString("apis:payments-gateway/v1/prepare-payment"),
			checkUserPurchaseSettings = p.fromString("apis:payments-gateway/v1/check-user-purchase-settings"),
		},
		purchaseWarning = {
			getPurchaseWarning = function(p2: string?, p3: number?, flag: boolean?)
				local text

				if p2 ~= nil then
					text = string.format("%s?mobileProductId=%s", "apis:purchase-warning/v1/purchase-warnings", p2)
				elseif p3 ~= nil then
					text = string.format("%s?productId=%d", "apis:purchase-warning/v1/purchase-warnings", p3)
				else
					warn(string.format(
						"%s - Invalid parameters, needs mobileProductId or productId",
						tostring(script.Name)
					))
					return nil
				end

				if flag then
					text = string.format("%s&is13To17ScaryModalEnabled=True", text)
				end

				return p.fromString(text)()
			end,
			ackPurchaseWarning = p.fromString("apis:purchase-warning/v1/purchase-warnings/acknowledge"),
		},
		vngPayments = {
			getVngShopUrl = p.fromString("apis:vng-payments/v1/getVngShopUrl"),
		},
		info = {
			developerProduct = p.fromString("www:developer-product/{universeId}/product/{productId}"),
		},
	}
end