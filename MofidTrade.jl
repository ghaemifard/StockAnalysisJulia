module Mofid
using HTTP
using TranscodingStreams, CodecZlib, Libz
using JSON
using DataFrames
using Dates
include("Utils.jl")


banList = ["ساينا", "ساینا1", "ساینا", "خشرق", "خشرق", "شجم", "شجم", "كفپارس", "کفپارس", "خفنر", "خفنر", "دامين", "دامین", "", "", "", "", "", "", "", "", "",]


basic_auth = "31c9397b-f77a-4c2d-9456-6b0e4cef377f"


onEasy = false
# onEasy = true

jalali = "1402/04/28"


authorization = """ Bearer eyJhbGciOiJSUzI1NiIsImtpZCI6ImI3MmYyMjczZTE4YTQ0YjQ5OTFmMDg3ODIzNzQyYmI1IiwidHlwIjoiYXQrand0In0.eyJuYmYiOjE2ODIzOTkzMDMsImV4cCI6MTY4MjQyMDkwMywiaXNzIjoiaHR0cHM6Ly9hY2NvdW50LmVtb2ZpZC5jb20iLCJhdWQiOlsiZWFzeTJfYXBpIiwiaHR0cHM6Ly9hY2NvdW50LmVtb2ZpZC5jb20vcmVzb3VyY2VzIl0sImNsaWVudF9pZCI6ImVhc3kyX2NsaWVudF9wa2NlIiwic3ViIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwiYXV0aF90aW1lIjoxNjgyMzk5MjE4LCJpZHAiOiJsb2NhbCIsInBrIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwidHdvX2ZhY3Rvcl9lbmFibGVkIjoiZmFsc2UiLCJwcmVmZXJyZWRfdXNlcm5hbWUiOiIxYmNkNWNmOS1kOGQwLTRiMWUtODdmYy1kNjI0ODdkY2M3YzAiLCJuYW1lIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwiZW1haWwiOiJnaGFlbWlmYXJkQGF1dC5hYy5pciIsInBob25lX251bWJlciI6IjA5MTcxMDIzMzE4IiwiZGlzcGxheV9uYW1lIjoi2YXYrdmF2K8g2YLYp9uM2YXbjCDZgdix2K8iLCJmaXJzdG5hbWUiOiLZhdit2YXYryIsImxhc3RuYW1lIjoi2YLYp9uM2YXbjCDZgdix2K8iLCJuYXRpb25hbF9pZCI6IjIyODA1MjE5ODkiLCJuYXRpb25hbF9pZF92ZXJpZmllZCI6InRydWUiLCJjdXN0b21lcl9pc2luIjoiMTEyOTIyODA1MjE5ODkiLCJjcmVhdG9yX2NsaWVudCI6IlJlZ1dlYkFwcCIsImNvbnRyYWN0IjpbIlRlc3RDb250cmFjdF8xLjAiLCJXYWxsZXRDb250cmFjdF8xLjEiLCJFY29udHJhY3RfMi4wIl0sInNjb3BlIjpbIm9wZW5pZCIsInByb2ZpbGUiLCJlYXN5Ml9hcGkiXSwiYW1yIjpbInB3ZCJdfQ.jEX0ON1A2bbq3mPpddsR3t4Cw0-1FqOsZ0zZ7aMT6FU2epMbJywIN9rJa9hozTRw3JgRPUVP_xCqCcFnEzZRGkdWk6PzqsArTYt-qcyYXUlQtbUxv5X_GQh5AqPq5XU_2bvID4ieAxOoME84IXf7eOqkidS_KmQ1IzuHPS2PyM2EQV3ssMgHjDBiztvXjL8FPqnrySpdaxQJx3JzmFd0rOQXX1i-n_XCqyblk5luxvwJJ-A2Lg_K_oab0O80-MLOV5HHO93fajtXd7Gi7k4DhYrHVe-daDspfML-Qa_K8oGLpPqntvgeQmu430K7dVSWv5b8xej0KqXvUSiX8Th84Q """


runCont = true
const buyReqs = []

portfolio = Dict()

function setRunning(bl)
    global runCont
    runCont = bl
end

mutable struct BuyReqest
    isin::String
    price::Int64
    amount::Int64
    yfinal::Int64
    sold::Bool
    rond::Int64
end

mutable struct SellRef
    dlPorto::Bool
end

function setEasy(bl::Bool)
    onEasy = bl
end
function setEasyAuth(at)
    authorization = at
end


function calculateOfferPrice(price, yfinal, rond=0)
    darsad = 2.4
    per = givePercentSigned(price, yfinal) + darsad
    per = per / 100

    if (rond == 50)
        val1 = trunc(Int64, (per * yfinal + yfinal) + 50)
        val2 = trunc(Int64, val1 / 50)
        return val2 * 50

    elseif rond == 10
        return trunc(Int64, ((per * yfinal + yfinal) + 5) / 10) * 10

    else
        return trunc(Int64, per * yfinal + yfinal)
    end
end

function checkPorto()
    df = dailyPortfolio()
    for req in buyReqs

        if !req.sold
            row = filter(r -> r.isin == req.isin, df)

            if nrow(row) == 1 && row.onBoardBuy[1] == 0

                sellPrice = calculateOfferPrice(req.price, req.yfinal, req.rond)
                try
                    @info "sellPrice is $(sellPrice)"
                    @async sellOnMoifd(sellPrice, req.amount, req.isin, true, req.rond)
                    req.sold = true
                catch
                    @warn "cant sell $(req.isin) at price $(sellPrice)"
                end

            end
        end
    end
end

function checkPortoEverySec()
    @async while runCont
        # @async checkPorto()
        @async dailyPortfolio()
        sleep(3)
    end
end

function checkOrder()
    df = openOrders()

    now = Dates.now()
    tNow = Time(now)
    for d in eachrow(df)
        d.symbol ∈ banList && continue
        if (d.sideid != 86)
            oTime = parse(Time, d.time)
            if (timeToSecs(tNow) - timeToSecs(oTime) > 20)
                deleteOnMoifd(d.orderId)
            end
        end
    end
end

function checkOrderEverySec()
    @async while runCont
        @async checkOrder()
        sleep(rand(10:14))
    end
end


function setAuthentication(auth::String)
    global basic_auth
    basic_auth = auth
end

function sellOnMoifd(price, count, isin, repeat=false, rond=0)
    @info "selling is ok"
    url = "https://api2.mofidonline.com/Web/V1/Order/Post"
    sellJson = """ {"IsSymbolCautionAgreement":false,"CautionAgreementSelected":false,"IsSymbolSepahAgreement":false,"SepahAgreementSelected":false,"orderCount":ccc,"orderPrice":ppp,"FinancialProviderId":1,"minimumQuantity":0,"maxShow":0,"orderId":0,"isin":"iii","orderSide":"86","orderValidity":74,"orderValiditydate":null,"shortSellIsEnabled":false,"shortSellIncentivePercent":0} """

    iPrice = parse(Int64, "$(price)")
    iCount = parse(Int64, "$(count)")
    val = iPrice * iCount
    rond0 = (rond == 0) ? 1 : rond
    if repeat && (val > 20_000_000)
        topRange = trunc(Int64, count / 3)
        lowRange = trunc(Int64, count / 4)
        count1 = rand(lowRange:topRange)
        price1 = price - (rond0 * 2)

        count2 = rand(lowRange:topRange)
        price2 = price + (rond0 * 3)

        count = count - (count1 + count2)

        @async begin
            sleep(4)
            sellOnMoifd(price1, count1, isin, false, rond)
            sleep(1)
            sellOnMoifd(price2, count2, isin, false, rond)
        end
    end
    if onEasy
        sellOnEasy(price,count,isin)
        return
    end
    sellJson = replace(sellJson, "ppp" => "$(price)")
    sellJson = replace(sellJson, "iii" => "$(isin)")
    sellJson = replace(sellJson, "ccc" => "$(count)")

    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "Content-Length" => "$(length(sellJson))",
        "Content-Type" => "application/json"]

    HTTP.post(url, headers=hdrs, body=sellJson)
    # if(repeat)
    #     sleep(1.3)
    #     sellOnMoifd(price,count,isin,false)
    # end
end

function buyOnMoifd(price, count, isin, yfinal=0, rond=0)

    url = "https://api2.mofidonline.com/Web/V1/Order/Post"
    sellJson = """{"IsSymbolCautionAgreement":false,"CautionAgreementSelected":false,"IsSymbolSepahAgreement":false,"SepahAgreementSelected":false,"orderCount":ccc,"orderPrice":ppp,"FinancialProviderId":1,"minimumQuantity":0,"maxShow":0,"orderId":0,"isin":"iii","orderSide":"65","orderValidity":74,"orderValiditydate":null,"shortSellIsEnabled":false,"shortSellIncentivePercent":0}"""
 

    sellJson = replace(sellJson, "ppp" => "$(price)")
    sellJson = replace(sellJson, "iii" => "$(isin)")
    sellJson = replace(sellJson, "ccc" => "$(count)")

    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "Content-Length" => "$(length(sellJson))",
        "Content-Type" => "application/json"]

    # @info "$(price) $(count) $(price * count) $(isin)"
    if onEasy
        buyOnEasy(price,count,isin)
    else
        HTTP.post(url, headers=hdrs, body=sellJson)
    end
    

    bq = BuyReqest(isin, price, count, yfinal, false, rond)

    push!(buyReqs, bq)
end
function deleteOnMoifd(orderId)
    url = "https://api2.mofidonline.com/Web/V1/Order/Delete"
    sellJson = "[\"$(orderId)\"]"


    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "Content-Length" => "$(length(sellJson))",
        "Content-Type" => "application/json"]

    HTTP.post(url, headers=hdrs, body=sellJson)
end

function openOrders()

    url = "https://api2.mofidonline.com/Web/V1/Order/GetOpenOrder/OpenOrder"

    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "X-Requested-With" => "XMLHttpRequest",
        "Accept-Encoding" => "gzip"]

    resp = HTTP.get(url, headers=hdrs)
    # body = String(transcode(GzipDecompressor, resp.body))
    body = String(resp.body)

    prs = JSON.parse(body)
    res = DataFrame()
    datas = prs["Data"]
    for data in datas
        orderId = data["orderid"]
        time = data["time"]
        dtime = data["dtime"]
        orderPrice = data["orderprice"]
        symbol = data["symbol"]
        qunatity = data["qunatity"]
        # sell=86
        sideId = data["ordersideid"]
        push!(res, (; symbol=symbol, qunatity=qunatity, orderId=orderId, time=time, orderPrice=orderPrice, sideid=sideId))
    end
    return res
end

function dailyPortfolio()
    url = "https://api2.mofidonline.com/Web/V1/DailyPortfolio/Get/DailyPortfolio?symbolIsin="



    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "X-Requested-With" => "XMLHttpRequest",
        "Accept-Encoding" => "gzip"]

    resp = HTTP.get(url, headers=hdrs)
    # body = String(transcode(GzipDecompressor, resp.body))
    body = String(resp.body)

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

        res = (; symbol=symbol, isin=isin, state=state, amount=amount, onBoardSell=onBoardSell, onBoardBuy=onBoardBuy, averagePrice=averagePrice, time=Time(Dates.now()))
        if !haskey(portfolio, isin)
            parse(Int64, "$(onBoardBuy)") == 0 && parse(Int64, "$(amount)") > 0 && begin
                    portfolio[isin] = res
                end
        elseif parse(Int64, "$(amount)") != parse(Int64, "$(portfolio[isin].amount)") && parse(Int64, "$(onBoardBuy)") == 0
            # portfolio[isin].amount = amount
            # portfolio[isin].averagePrice = averagePrice
            portfolio[isin] = (; symbol=symbol, isin=isin, state=state, amount=amount, onBoardSell=onBoardSell, onBoardBuy=onBoardBuy, averagePrice=averagePrice, time=portfolio[isin].time)

        end

        push!(df, res)
    end
    return df
end

function moneyStatus()

    if onEasy 
        return moneyStatusEasy()
    end
    url = "https://api2.mofidonline.com/Web/V1/Accounting/Remain"

    hdrs = ["Authorization" => " BasicAuthentication  $(basic_auth)",
        "Origin" => "https://mofidonline.com",
        "X-Requested-With" => "XMLHttpRequest",
        "Accept-Encoding" => "gzip"]

    resp = HTTP.get(url, headers=hdrs)
    # body = String(transcode(GzipDecompressor, resp.body))
    body = String(resp.body)

    prs = JSON.parse(body)
    data = prs["Data"]

    myTotalMoney = data["RealBalance"]
    myBlockedMoney = data["BlockedBalance"]
    myUsableMoney = data["AccountBalance"]
    return (totalMoney=myTotalMoney, blockedMoney=myBlockedMoney, usableMoney=myUsableMoney)
end


function sellOnEasy(price, count, isin)
    j_son = """ {"isin":"iii","financeId":1,"quantity":ccc,"price":ppp,"side":1,"validityType":74,"validityDateJalali":"$(jalali)","easySource":1,"referenceKey":"","cautionAgreementSelected":false} """
    url = "https://easy-api.emofid.com/easy/api/OmsOrder"

   
    j_son = replace(j_son, "ppp" => "$(price)")
    j_son = replace(j_son, "iii" => "$(isin)")
    j_son = replace(j_son, "ccc" => "$(count)")

    hdrs = ["accept" => "application/json, text/plain, */*",
        "accept-encoding" => "gzip",
        "accept-language" => "en-US,en;q=0.9",
        "authorization" => "$(authorization)",
        "origin"=>"https://d.easytrader.emofid.com",
        "Content-Type"=>"application/json", 
        "referer"=>"https://d.easytrader.emofid.com/", 
        "user-agent"=>"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/106.0.0.0 Safari/537.36"]
    
    resp = HTTP.post(url, headers=hdrs, body=j_son)
    # body = String(transcode(GzipDecompressor, resp.body))
    body = String(resp.body)
    @info body

end

function buyOnEasy(price, count, isin)
    j_son = """ {"isin":"iii","financeId":1,"quantity":ccc,"price":ppp,"side":0,"validityType":74,"validityDateJalali":"$(jalali)","easySource":1,"referenceKey":"","cautionAgreementSelected":false} """
    url = "https://easy-api.emofid.com/easy/api/OmsOrder"
    
   
    j_son = replace(j_son, "ppp" => "$(price)")
    j_son = replace(j_son, "iii" => "$(isin)")
    j_son = replace(j_son, "ccc" => "$(count)")

    hdrs = ["accept" => "application/json, text/plain, */*",
        "accept-encoding" => "gzip",
        "accept-language" => "en-US,en;q=0.9",
        "authorization" => "$(authorization)",
        "origin"=>"https://d.easytrader.emofid.com",
        "Content-Type"=>"application/json", 
        "referer"=>"https://d.easytrader.emofid.com/", 
        "user-agent"=>"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/106.0.0.0 Safari/537.36"]
    
    resp = HTTP.post(url, headers=hdrs, body=j_son)
    
    # body = String(transcode(GzipDecompressor, resp.body))
    body = String(resp.body)
    @info body

end

function moneyStatusEasy()
    url = "https://easy-api.emofid.com/easy/api/Money/GetRemain"
    hdrs = ["accept" => "application/json, text/plain, */*",
        "accept-encoding" => "gzip",
        "accept-language" => "en-US,en;q=0.9",
        "authorization" => "$(authorization)",
        "origin"=>"https://d.easytrader.emofid.com",
        "referer"=>"https://d.easytrader.emofid.com/", 
        "user-agent"=>"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/106.0.0.0 Safari/537.36"]

        resp = HTTP.get(url, headers=hdrs)  
        # body = String(transcode(GzipDecompressor, resp.body))
        body = String(resp.body)
        @info body
        prs = JSON.parse(body)

        data = prs
        myTotalMoney = data["realBalance"]
    myBlockedMoney = data["blockedBalance"]
    myUsableMoney = data["accountBalance"]

    return (totalMoney=myTotalMoney, blockedMoney=myBlockedMoney, usableMoney=myUsableMoney)
end



end