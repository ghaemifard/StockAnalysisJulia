using HTTP
using TranscodingStreams, CodecZlib, Libz
using JSON
using DataFrames
using Dates
include("Utils.jl")

onEasy = false
# onEasy = true

jalali = "1401/10/7"
authorization = """ Bearer eyJhbGciOiJSUzI1NiIsImtpZCI6ImI3MmYyMjczZTE4YTQ0YjQ5OTFmMDg3ODIzNzQyYmI1IiwidHlwIjoiYXQrand0In0.eyJuYmYiOjE2NzIzMjA4NDYsImV4cCI6MTY3MjM0MjQ0NiwiaXNzIjoiaHR0cHM6Ly9hY2NvdW50LmVtb2ZpZC5jb20iLCJhdWQiOlsiZWFzeTJfYXBpIiwiaHR0cHM6Ly9hY2NvdW50LmVtb2ZpZC5jb20vcmVzb3VyY2VzIl0sImNsaWVudF9pZCI6ImVhc3kyX2NsaWVudF9wa2NlIiwic3ViIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwiYXV0aF90aW1lIjoxNjcyMzIwODQ1LCJpZHAiOiJsb2NhbCIsInBrIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwidHdvX2ZhY3Rvcl9lbmFibGVkIjoiZmFsc2UiLCJwcmVmZXJyZWRfdXNlcm5hbWUiOiIxYmNkNWNmOS1kOGQwLTRiMWUtODdmYy1kNjI0ODdkY2M3YzAiLCJuYW1lIjoiMWJjZDVjZjktZDhkMC00YjFlLTg3ZmMtZDYyNDg3ZGNjN2MwIiwiZW1haWwiOiJnaGFlbWlmYXJkQGF1dC5hYy5pciIsInBob25lX251bWJlciI6IjA5MTcxMDIzMzE4IiwiZGlzcGxheV9uYW1lIjoi2YXYrdmF2K8g2YLYp9uM2YXbjCDZgdix2K8iLCJmaXJzdG5hbWUiOiLZhdit2YXYryIsImxhc3RuYW1lIjoi2YLYp9uM2YXbjCDZgdix2K8iLCJuYXRpb25hbF9pZCI6IjIyODA1MjE5ODkiLCJuYXRpb25hbF9pZF92ZXJpZmllZCI6InRydWUiLCJjdXN0b21lcl9pc2luIjoiMTEyOTIyODA1MjE5ODkiLCJjb250cmFjdCI6WyJUZXN0Q29udHJhY3RfMS4wIiwiV2FsbGV0Q29udHJhY3RfMS4xIiwiRWNvbnRyYWN0XzIuMCJdLCJzY29wZSI6WyJvcGVuaWQiLCJwcm9maWxlIiwiZWFzeTJfYXBpIl0sImFtciI6WyJwd2QiXX0.mYHkFTrWoS_-6I0vopb7VA3WEuA1yhJ9iePXFyu-uVyjmRy3XzfHCelgKMjAL6V3va82G2AzgZ4Hbd4uUOz5zkEFumb2UlO_3n-ulTtPPIZj8oLjHV4k8lESBZtll9UK8C07vQA9JsqQr6U1PlnbPo_OHT_QuU94ZQercMkD8pS52w_zEHVHDBeEfLxSGJUq1iZdPHxPkHwf561FFjeiZezBQDvfXm2BWzy7lJ8EfilfSNagm5b8_qVd5VbRMjyNBvSeoQPwb9iw6mRjUY7AQqkYKRyOyjO2kGaADdf50Q5aicfRb3e22k2XSC6C6vdm74JVbwLlh_hEupMwr3UL4g """

 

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
    body = String(transcode(GzipDecompressor, resp.body))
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
    
    body = String(transcode(GzipDecompressor, resp.body))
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
        body = String(transcode(GzipDecompressor, resp.body))
        @info body
        prs = JSON.parse(body)

        data = prs
        myTotalMoney = data["realBalance"]
    myBlockedMoney = data["blockedBalance"]
    myUsableMoney = data["accountBalance"]

    return (totalMoney=myTotalMoney, blockedMoney=myBlockedMoney, usableMoney=myUsableMoney)
end

 

