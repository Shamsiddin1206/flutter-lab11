# Lab 11 — REST API client with Cubit and Bloc

## Part 1 — Setup

**peek.dart output**
```
200
Essence Mascara Lash Princess
_Map<String, dynamic>
```

**Field types in product.json**
- Number: `price` 9.99 (decoded as double) and `weight` 4 (decoded as int). JSON has one
  number type, but Dart gives two, which is why the model casts to `num` and calls `toDouble()`.
- List of strings: `tags` → ["beauty", "mascara"] (also `images`)
- Nested object: `dimensions` → {width: 15.14, height: 13.08, depth: 22.99} (also `meta`)
- List of objects: `reviews` → each has rating, comment, date, reviewerName, reviewerEmail

**/products/0**
Status 404, body: ___ (paste what you got, e.g. {"message":"Product with id '0' not found"})
So an error response still has a JSON body, and the status has to be checked before parsing.

## Part 2 — Models

**`json['price'] as double` when the server sends 10:**
jsonDecode makes 10 an int, so the cast throws a TypeError ("type 'int' is not a subtype of
type 'double' in type cast"). It is found at RUN time, not compile time: json['price'] is
dynamic, so the compiler can't know what's inside. Fix: (json['price'] as num).toDouble().

**Why test fromJson with a saved file, not a live request:**
Fast, works offline, same result every time. If it fails, the bug is in my parsing, not the
server or the network. And it's still a real response shape, not JSON I invented.

**Decision on missing tags:** an empty list, not null. On screen "no tags" = "zero tags", and
widgets don't need null checks. brand stays String? because "no brand" is real information.

## Part 3 — API

Every failure ends as an ApiException with a sentence for the user:
- timeout (10 s) → "The server is taking too long…"
- no connection (http.ClientException) → "No connection…"
- 404 → "This item was not found."; other non-200 → "The server answered 500…"
- body is not JSON (FormatException) → "…could not read."
- JSON with the wrong shape (TypeError in fromJson) → "…unexpected format."

Status is checked before the body because error responses also have a JSON body.

## Part 4 — Cubit

**Leaving the screen during ?delay=3000 without the isClosed check:**
BlocProvider closes the Cubit when the route is popped. 3 s later the await finishes and
emit() is called on a closed Cubit → "Bad state: Cannot emit new states after calling close".
With the isClosed check the late result is just dropped.
What I saw: ___

**Why isA<ProductsLoaded>() instead of ProductsLoaded([...]):**
The states don't override ==, so two ProductsLoaded objects with the same products are
different objects and equals() fails. isA checks only the type (.having checks one field).
To compare by value: override == and hashCode (listEquals for the list), or extend Equatable
and list the fields in props. Product would need value equality too.

## Part 5 — Bloc

**T15 (debugDelayMs: 3000, search "phone" then quickly "laptop"):**
What I saw: ___ (expected: one spinner, then only laptop results. The phone answer arrived
but restartable() had cancelled its handler, so its emit was ignored.)

## Checkpoint questions

**1. One product from HTTP to screen:**
String (response.body, ProductApi._get, lib/data/product_api.dart)
→ Map<String, dynamic> (jsonDecode, same _get)
→ ProductPage / Product (ProductPage.fromJson → Product.fromJson, lib/models/)
→ ProductsLoaded state (ProductsCubit._loadFirstPage, lib/cubit/products_cubit.dart)
→ BlocBuilder switch → ListView → ProductTile (lib/screens/products_screen.dart,
  lib/widgets/product_tile.dart)

**2. Errors getProducts can hit and what the user sees:**
Timeout, no connection, non-200 status (404/500), invalid JSON, wrong JSON shape. All become
ApiException. On first load or Retry the user sees ProductsError: a message with a Retry
button. During load more the list stays and the footer shows the error with the button.

**3. Cubit vs Bloc:**
Cubit = methods. Good when the screen just asks for something (load, loadMore, refresh) and
the order of calls is simple, like the product list. Bloc = events + transformers. Worth it when
input is a stream of user events and HOW they're processed matters (cancel, debounce, drop),
like search, where a new query can arrive before the old one answers.

**4. restartable():**
When a new event arrives while the previous handler is still running, it cancels the old
handler and its later emits are ignored. With the default (concurrent) transformer both
handlers run; if "phone" answers after "laptop", the user typed laptop but sees phone results.

**5. Why widgets never call http.get or read a Map:**
1) Testability and one place for errors: logic is tested without widgets or network, and
   errors are handled once in ProductApi, not in every screen.
2) Type safety: a Map is dynamic, so a typo like json['titel'] fails only at run time on
   screen. Models let the compiler catch it, and a renamed field is fixed in one fromJson.
(Bonus: build() runs many times, so a request inside it would fire on every rebuild.)