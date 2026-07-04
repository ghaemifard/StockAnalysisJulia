using HTTP
using TranscodingStreams, CodecZlib, Libz
using JSON
using DataFrames
using Dates

function sellOnMoifd(price,count,isin,basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    url = "https://api2.mofidonline.com/Web/V1/Order/Post"
    sellJson = """ {"IsSymbolCautionAgreement":false,"CautionAgreementSelected":false,"IsSymbolSepahAgreement":false,"SepahAgreementSelected":false,"orderCount":ccc,"orderPrice":ppp,"FinancialProviderId":1,"minimumQuantity":0,"maxShow":0,"orderId":0,"isin":"iii","orderSide":"86","orderValidity":74,"orderValiditydate":null,"shortSellIsEnabled":false,"shortSellIncentivePercent":0} """

 
    sellJson = replace(sellJson,"ppp"=>"$(price)")
    sellJson = replace(sellJson,"iii"=>"$(isin)")
    sellJson = replace(sellJson,"ccc"=>"$(count)")

    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
            "Origin"=>"https://mofidonline.com",
            "Content-Length"=>"$(length(sellJson))",
            "Content-Type"=>"application/json" ]

    HTTP.post(url,headers = hdrs, body=sellJson)
end

function buyOnMoifd(price,count,isin,basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    url = "https://api2.mofidonline.com/Web/V1/Order/Post"
    sellJson = """{"IsSymbolCautionAgreement":false,"CautionAgreementSelected":false,"IsSymbolSepahAgreement":false,"SepahAgreementSelected":false,"orderCount":ccc,"orderPrice":ppp,"FinancialProviderId":1,"minimumQuantity":0,"maxShow":0,"orderId":0,"isin":"iii","orderSide":"65","orderValidity":74,"orderValiditydate":null,"shortSellIsEnabled":false,"shortSellIncentivePercent":0}"""

    

    sellJson = replace(sellJson,"ppp"=>"$(price)")
    sellJson = replace(sellJson,"iii"=>"$(isin)")
    sellJson = replace(sellJson,"ccc"=>"$(count)")

    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
            "Origin"=>"https://mofidonline.com",
            "Content-Length"=>"$(length(sellJson))",
            "Content-Type"=>"application/json" ]

    HTTP.post(url,headers = hdrs, body=sellJson)
end
function deleteOnMoifd(orderId,basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    url = "https://api2.mofidonline.com/Web/V1/Order/Delete"
    sellJson = "[\"$(orderId)\"]"

    
    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
            "Origin"=>"https://mofidonline.com",
            "Content-Length"=>"$(length(sellJson))",
            "Content-Type"=>"application/json" ]

    HTTP.post(url,headers = hdrs, body=sellJson)
end

function openOrders(basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    
    url = "https://api2.mofidonline.com/Web/V1/Order/GetOpenOrder/OpenOrder"

    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
                "Origin"=>"https://mofidonline.com" ,
                "X-Requested-With"=>"XMLHttpRequest",
                "Accept-Encoding"=>"gzip"]

    resp = HTTP.get(url,headers = hdrs)
    body = String(transcode(GzipDecompressor, resp.body))

    prs = JSON.parse(body)
    res = DataFrame()
    datas = prs["Data"]
    for data in datas
        orderId=data["orderid"]
        time = data["time"]
        dtime = data["dtime"]
        orderPrice = data["orderprice"]
        symbol = data["symbol"]
        qunatity = data["qunatity"]
        push!(res,(;symbol=symbol, qunatity=qunatity, orderId=orderId, time=time, orderPrice=orderPrice ))
    end
    return res
end

function dailyPortfolio(basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    url = "https://api2.mofidonline.com/Web/V1/DailyPortfolio/Get/DailyPortfolio?symbolIsin="

    

    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
                    "Origin"=>"https://mofidonline.com" ,
                    "X-Requested-With"=>"XMLHttpRequest",
                    "Accept-Encoding"=>"gzip"]

    resp = HTTP.get(url,headers = hdrs)
    body = String(transcode(GzipDecompressor, resp.body))
     
    df = DataFrame()
    prs = JSON.parse(body)
    datas = prs["Data"]
    for data in datas
          state = data["SymbolState"] # - means ok
          amount = data["RunTimeShareCount"]
          symbol = data["InsCode"]
          cdn_amount = data["CSDPortfolioCount"]
          onBoardSell = data["OnBoardSell"]
          onBoardBuy = data["OnBoardBuy"]
          isin = data["ISIN"]
          averagePrice = data["TotalAveragePrice"] 
          push!(df,(;symbol=symbol,isin=isin, state = state, amount = amount, onBoardSell = onBoardSell, onBoardBuy=onBoardBuy, averagePrice = averagePrice ))
    end 
    return df
end
 
function moneyStatus(basic_auth="cfd2373b-0af4-4b33-8784-33f5a567a098")
    url = "https://api2.mofidonline.com/Web/V1/Accounting/Remain"
 
    hdrs = ["Authorization"=>" BasicAuthentication  $(basic_auth)",
                    "Origin"=>"https://mofidonline.com" ,
                    "X-Requested-With"=>"XMLHttpRequest",
                    "Accept-Encoding"=>"gzip"]

    resp = HTTP.get(url,headers = hdrs)
    body = String(transcode(GzipDecompressor, resp.body))

    prs = JSON.parse(body)
    data = prs["Data"]

    myTotalMoney = data["RealBalance"]
    myBlockedMoney = data["BlockedBalance"]
    myUsableMoney = data["AccountBalance"]

    return (totalMoney = myTotalMoney, blockedMoney = myBlockedMoney, usableMoney = myUsableMoney)
end

@info dailyPortfolio()




