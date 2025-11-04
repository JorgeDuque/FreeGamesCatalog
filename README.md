<h1><b>Free Games Catalog</b></h1>
This SwiftUI app downloads data from the <a href="https://www.freetogame.com/api/games" target="_blank">FreeToGame API</a>, stores it locally for offline use, allows editing and logically deleting a record. Built using the MVVM architecture

<h2>Features</h2>
<u>
  <li>Fetch the full game list from <a href="https://www.freetogame.com/api/games" target="_blank">FreeToGame API</a></li>
  <li>Store data locally using Core Data</li>
  <li>Search by title, category, platform, or publisher</li>
  <li>Show genre suggestions while typing in the search bar</li>
  <li>Edit game records and perform logical delete</li>
  <li>Unit tests for JSON decoding logic and repository flow</li>
</u>
<br>
<h2>Architecture Overview</h2>
This app uses the MVVM architecture and a repository layer that connects Core Data and the API
<h3>Swift UI</h3>
Startup, List and Detail Views
<h3>ViewModels</h3>
Startup and GameList ViewModels
<h3>Repository Layer</h3>
GameRepository
<h3>Networking and Core Data</h3>
GameEntity (Core Data), GameService (API client), GameDTO (API payload mapped to Swift)
<br><br>
<h2>Technical Decisions</h2>
<h3>Architecture</h3>
MVVM + Repository layer keeps logic separate from the UI, the repository is the only layer touching Core Data or the API
<h3>Core Data</h3>
The syncAllGames() function runs on app launch to download all games from the API, it runs on a background thread while the main thread shows a spinner and a label indicating the user that the data is being downloaded 
<h3>Logical Delete</h3>
When the user deletes a game, instead of deleting the data from core data, the flag isDeletedLogically is set as true so that the game can be hidden from the gameList and shown when the toggle "Show deleted" is tapped
<h3>Game Data</h3>
The raw data from the API is mapped to Swift using GameDTO and the struct used in SwiftUI views is GameViewData
<h3>Unit tests</h3>
The repository uses a protocol to allow for a stub to be used in unit tests
<br><br>
<h2>Screens & app flow</h2>

| Screen                | Description                                                                                                                                                                                                                     |
| :-------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1. Startup Screen** | Downloads the full game catalog from the FreeToGame API and stores it in Core Data while displaying a spinner and a label indicating the user that the data is being downloaded. When the sync finishes, the app transitions to the list view |
| **2. Game List**      | A searchable game list. Users can filter by title, category, platform, or publisher and game genre suggestions are shown when the user is taps the search bar                                 |
| **3. Game Detail**    | Shows the game’s cover image, title, summary, genre, and metadata (publisher, developer, release date) as well as buttons to edit or delete (logical delete)                |
| **4. Edit Game**      | Shows a form sheet to editing a game’s title, genre, and summary. When the user taps save, Core Data is updated and the detail view is refreshed                                                                                         |

<br>
<h2>Unit tests</h2>

| Test                                    | What it verifies                                              |
| --------------------------------------- | ------------------------------------------------------------- |
| `test_decodesGameDTO_fromFixture()`     | Verify the sample JSON decodes correctly  |
| `test_inMemoryCoreData_syncAndFetch()`  | Verify the full repository flow (download data, save to core data and fetch)|
