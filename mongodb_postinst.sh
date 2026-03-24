# # Check if MongoDB is running
# if ! pgrep -x "mongod" > /dev/null; then
#     echo "MongoDB is not running. Starting MongoDB..."
#     sudo systemctl start mongod
#     sleep 5
# fi
# # MongoDB connection details
# MONGO_URI="mongodb://localhost:27017"
# DB_NAME="admin"
# COLLECTION_NAME="hmi_config"
# COLLECTION_NAME_1="speed_config"
# # Path to the JSON file
# JSON_FILE_PATH="/opt/QR_HMIApp/bin/config/hmi_config.json"
# JSON_FILE_PATH_1="/opt/QR_HMIApp/bin/config/speed_config.json"
# # Check if the JSON file exists
# if [ ! -f "$JSON_FILE_PATH" ]; then
#     echo "Error: JSON file not found at $JSON_FILE_PATH"
#     exit 1
# fi
# # Insert the JSON data into MongoDB using the mongo shell
# mongo $MONGO_URI --eval "
#     mydb = mydb.getSiblingDB('$DB_NAME');
#     mydb.$COLLECTION_NAME.drop();  // Drop the collection to remove old data
#     var jsonData = cat('$JSON_FILE_PATH');
#     mydb.$COLLECTION_NAME.insertOne(JSON.parse(jsonData));
#     print('Document inserted into $COLLECTION_NAME');
# "
# mongo $MONGO_URI --eval "
#     mydb = mydb.getSiblingDB('$DB_NAME');
#     mydb.$COLLECTION_NAME_1.drop();  // Drop the collection to remove old data
#     var jsonData = cat('$JSON_FILE_PATH_1');
#     mydb.$COLLECTION_NAME_1.insertOne(JSON.parse(jsonData));
#     print('Document inserted into $JSON_FILE_PATH_1');
# "
# echo "MongoDB collection and document updated successfully."
# exit 0
#!/bin/bash
# Check if MongoDB is running
if ! pgrep -x "mongod" > /dev/null; then
    echo "MongoDB is not running. Starting MongoDB..."
    sudo systemctl start mongod
    sleep 5
fi
# MongoDB connection details
MONGO_URI="mongodb://localhost:27017"
DB_NAME="admin"
COLLECTION_NAME="hmi_config"
COLLECTION_NAME_1="speed_config"

# Path to the JSON files
# For production on AGV:
JSON_FILE_PATH="/opt/QR_HMIApp/bin/config/hmi_config.json"
JSON_FILE_PATH_1="/opt/QR_HMIApp/bin/config/speed_config.json"

# For local testing (using workspace files):
# JSON_FILE_PATH="/mnt/c/Users/Admin/Downloads/agv300_hmi_cicd/App/config/hmi_config.json"
# JSON_FILE_PATH_1="/mnt/c/Users/Admin/Downloads/agv300_hmi_cicd/App/config/speed_config.json"
# Check JSON file existence
if [ ! -f "$JSON_FILE_PATH" ] || [ ! -f "$JSON_FILE_PATH_1" ]; then
    echo "One or more JSON files not found."
    exit 1
fi
# Function to merge missing fields
merge_json(){
  local collection="$1"
  local json_path="$2"

  mongo "$MONGO_URI" --quiet --eval "
    const mydb = db.getSiblingDB('$DB_NAME');
    const fs = cat('$json_path');
    const newDoc = JSON.parse(fs);
    const oldDoc = mydb.$collection.findOne();

    if (!oldDoc) {
      mydb.$collection.insertOne(newDoc);
      print('Inserted new document into $collection');
    } else {
      let updateFields = {};
      for (let key in newDoc) {
        if (!(key in oldDoc)) {
          updateFields[key] = newDoc[key];
        }
      }
      if (Object.keys(updateFields).length > 0) {
        mydb.$collection.updateOne({}, { \$set: updateFields });
        print('Updated $collection with new fields:', JSON.stringify(updateFields));
      } else {
        print('No new fields to update in $collection');
      }
    }
  "
}

# Function to update root level field in speed_config from JSON file
update_level_fields() {
  local json_path="$1"
  
  mongo "$MONGO_URI" --quiet --eval "
    const mydb = db.getSiblingDB('$DB_NAME');
    const fs = cat('$json_path');
    const newDoc = JSON.parse(fs);
    const oldDoc = mydb.$COLLECTION_NAME_1.findOne();
    
    if (newDoc && oldDoc) {
      // Only update the root level object if it exists
      if (newDoc.level !== undefined) {
        mydb.$COLLECTION_NAME_1.updateOne({}, { \$set: { 'level': newDoc.level } });
        print('Updated level field:', JSON.stringify(newDoc.level));
      } else {
        print('No level field found in JSON');
      }
    }
  "
}

# Run for both collections
merge_json "$COLLECTION_NAME" "$JSON_FILE_PATH"
merge_json "$COLLECTION_NAME_1" "$JSON_FILE_PATH_1"

# Update level fields in speed_config from JSON file
update_level_fields "$JSON_FILE_PATH_1"

echo "MongoDB documents updated (new fields only)."
exit 0
