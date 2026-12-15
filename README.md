# ZKPassport for iOS

The Swift package of the [ZKPassport mobile SDK](https://github.com/zkpassport/zkpassport-packages/tree/mobile-sdk-v0.1.3/mobile-sdk).
It lets an iOS app prove facts about a user's ID, such as "18 or older", on the SDK's own screens. The app's server
checks the proofs with `verify()` from `@zkpassport/sdk`.

## Install

In Xcode: File > Add Package Dependencies, `https://github.com/zkpassport/zkpassport-swift`, exact version
`0.1.3`, product `ZKPassport`.

## Use it

```swift
import ZKPassport

let zkPassport = ZKPassport(domain: "example.com")
let request = try zkPassport.createRequest(
    query: Query(age: AgeBounds(min: 18)),
    service: Service(scope: "signup", uniqueIdentifierType: .nonSalted)
)
let result = try await request.start(from: viewController) // throws CancellationError when the user closes it
// result.json: send it to your server
```

What the app needs (NFC entitlement and texts), the server side and the limits are in the
[SDK's readme](https://github.com/zkpassport/zkpassport-packages/tree/mobile-sdk-v0.1.3/mobile-sdk). This package is released from
there: make changes there, not here.
