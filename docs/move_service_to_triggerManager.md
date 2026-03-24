# Skill: Move ROS Service DB Handlers from Backend to TriggerManager

## Context

`Backend` (Qt HMI node) was hosting ROS service servers that own **pallet queue DB logic**.  
Those services are logically owned by the robot control pipeline, so they belong in `TriggerManager` (system_agf node).

Services moved:
| Service name | ROS topic |
|---|---|
| `lookupPalletModel` | internal helper |
| `servicePopPalletCallback` | `conveyor_buffer/pop_buffer_last` |
| `serviceLookupPalletCallback` | `conveyor_buffer/get_buffer_last` |

---

## Step-by-step

### 1. Copy utility headers to the target package

The moved code depends on `JsonKeys` and `ResponseFormat` which only existed in `qt_hmi`.  
Copy / recreate them in `agf_system/include/system_agf/`:

```
ultis.h          ← JsonKeys  (field name constants)
responseFormat.h ← ResponseFormat class declaration
```

Add `src/responseFormat.cpp` and register it in `agf_system/CMakeLists.txt`:

```cmake
add_executable(system_agf_node
  ...
  src/responseFormat.cpp   # ← add this line
)
```

### 2. Extend MongoDBHandler with the needed DB methods

`Backend` used `MongoDBClient` (singleton with a connection pool).  
`TriggerManager` already uses `MongoDBHandler` (owns its own `mongocxx::client`).  
To avoid a second `mongocxx::instance`, add the methods directly to `MongoDBHandler`:

```cpp
// db.h  – new declarations
void fetchFromCollection(const std::string& collectionName,
                         const std::string& filter,
                         std::string& fetchedStr);

void removeMidleCollection(const std::string& collectionName,
                           const std::string& filter);

int  getCollectionSize(const std::string& collectionName);
```

Implement them in `db.cpp` using the existing `database` member.

### 3. Update agfTriggerManager.h

Add private members:

```cpp
#include "system_agf/ultis.h"
#include "system_agf/responseFormat.h"
#include <mutex>

// inside class TriggerManager private:
ros::ServiceServer m_popBufferServer;
ros::ServiceServer m_lookupBufferServer;

std::string m_collection_queue = "pallet_queue";
std::string m_collection_model = "pallet_model";
std::mutex  m_dbMutex;
JsonKeys    m_keys;
```

Remove the now-unused clients `m_popBufferLast` and `m_getBufferLast`.

Add public method declarations:

```cpp
json lookupPalletModel(const std::string& model, const std::string& count);
bool servicePopPalletCallback(std_stamped_msgs::StringService::Request&,
                               std_stamped_msgs::StringService::Response&);
bool serviceLookupPalletCallback(std_stamped_msgs::StringService::Request&,
                                  std_stamped_msgs::StringService::Response&);
```

### 4. Update the TriggerManager constructor

Remove `waitForService` + `serviceClient` calls for the two buffer services  
(the node now *hosts* them, not calls them).

Register the new service servers:

```cpp
m_popBufferServer    = m_nh.advertiseService("conveyor_buffer/pop_buffer_last",
                          &TriggerManager::servicePopPalletCallback,    this);
m_lookupBufferServer = m_nh.advertiseService("conveyor_buffer/get_buffer_last",
                          &TriggerManager::serviceLookupPalletCallback, this);
```

### 5. Refactor requestPop() / requestGet() to call DB directly

Instead of calling the ROS service (which this node now hosts itself), call the
callback directly:

```cpp
void TriggerManager::requestPop() {
    std_stamped_msgs::StringService::Request  req;
    std_stamped_msgs::StringService::Response res;
    servicePopPalletCallback(req, res);
    // use res.respond ...
}

json TriggerManager::requestGet() {
    std_stamped_msgs::StringService::Request  req;
    std_stamped_msgs::StringService::Response res;
    serviceLookupPalletCallback(req, res);
    return json::parse(res.respond, nullptr, false);
}
```

### 6. Implement the 3 methods in agfTriggerManager.cpp

See `src/agfTriggerManager.cpp` — section *"Pallet queue DB handlers (moved from Backend)"*.

Key pattern for each handler:

```
1. Build filter  {queueIndex: 1}
2. lock m_dbMutex → m_db.fetchFromCollection(m_collection_queue, ...)
3. Parse result json; erase "_id" and queueIndex field
4. Look up model: filter on Merchandise + Count in m_collection_model
5. merge_patch pallet + model json
6. Wrap in ResponseFormat → res.respond
7. (pop only) lock → m_db.removeMidleCollection(m_collection_queue, ...)
```

### 7. Clean up Backend

In `backend.h`: remove `pop_last_pallet`, `get_last_pallet` `ServiceServer` members,
`lookupPalletModel` declaration.

In `backend.cpp`: remove the service registrations and the 3 method bodies.

---

## Key rule

> A ROS node must not call a service it hosts itself via `ros::ServiceClient`.  
> Instead, extract the logic into a regular C++ method and call it directly.

---

## Files changed

| File | Change |
|---|---|
| `agf_system/include/system_agf/ultis.h` | **new** – JsonKeys |
| `agf_system/include/system_agf/responseFormat.h` | **new** – ResponseFormat header |
| `agf_system/src/responseFormat.cpp` | **new** – ResponseFormat impl |
| `agf_system/include/system_agf/db.h` | add 3 method declarations |
| `agf_system/src/db.cpp` | add 3 method implementations |
| `agf_system/include/system_agf/agfTriggerManager.h` | add members + method decls, remove unused clients |
| `agf_system/src/agfTriggerManager.cpp` | constructor, requestPop/Get, + 3 new implementations |
| `agf_system/CMakeLists.txt` | add responseFormat.cpp to executable |
| `qt_hmi/App/include/backend.h` | remove 3 service members + lookupPalletModel |
| `qt_hmi/App/src/backend.cpp` | remove service registrations + 3 method bodies |
