import requests 
import json
import boto3
import io

from datetime import datetime

aqi_api = "http://api.waqi.info/feed/tokyo?token=1b25e8b89d94ecbe1d5bfe5371c423842021c433"
now = datetime.now()



def get_city_from_coordinates(lat, lon):
    url = f"https://nominatim.openstreetmap.org/reverse"
    params = {
        'lat': lat,
        'lon': lon,
        'format': 'json',
        'zoom': 10,
        'addressdetails': 1,
        "accept-language": "en" 
    }

    headers = {
        'User-Agent': 'aqi-reverse-geocoder-script'
    }

    response = requests.get(url, params=params, headers=headers)
    if response.status_code == 200:
        data = response.json()
        address = data.get("address", {})
        city = address.get("city") 
        return city
    else:
        print("Reverse geocoding failed:", response.status_code)
        return None

def upload_file_to_s3(file_path,bucket_name,key_timestamp,city_name):
    s3_client = boto3.client('s3')
    s3_key = f's3_aqi_data/{city_name}_{key_timestamp}.json' 

    try:
        s3_client.upload_file(Filename=file_path, Bucket=bucket_name, Key=s3_key)
        print(f"Upload success file {file_path} to s3://{bucket_name}/{s3_key}")
    except Exception as e:
        print("Upload error:", e)
        
             
def extract_and_load():
    try: 
        response = requests.get(aqi_api)
        response_json = response.json()
        if response_json.get("status") =='ok':
        # print(response.json()) 
            file_name = 'aqi.json'
            with open(file_name, 'w', encoding='utf-8') as f:
                json.dump(response_json, f, indent=4)
                print("success write a json file")
            
            path = 'aqi.json'         
            bucket_name = 'aqi-data-pipeline'
            geo= response_json["data"]["city"]["geo"]
            city_name = get_city_from_coordinates(geo[0],geo[1])
            print("city: ",city_name)
            with open(path, 'r') as file:
                
                upload_file_to_s3(path,bucket_name,now, city_name) 
            print(response.text.encode('utf-8'))
            
            
        else:
            print("error with: ",response.text.encode('utf-8'))
                   
    except Exception as e:
        print("Request timeout" , e)        
    
    
if __name__ == '__main__':
   extract_and_load()      
