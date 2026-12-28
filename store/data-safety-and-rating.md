# Suggested Play Console answers

Based on the code and the merged release manifest of version 1.0.0. Read each
question yourself before submitting: you are responsible for the answers, and
Google changes the wording from time to time.

## Data safety

| Question | Answer | Why |
| --- | --- | --- |
| Does your app collect or share any of the required user data types? | **No** | The app has no internet permission and no server, so nothing is sent off the device by the app. Data processed only on the device does not count as collected. |
| Is all user data encrypted in transit? | Not asked after "No" | Nothing is transmitted. |
| Can users request that data is deleted? | Not asked after "No" | Users can delete everything in Settings. |

Sharing a reminder or PDF and saving a backup are started by the user, who picks
the destination in an Android system screen. Google's definition of "sharing"
excludes transfers that follow a specific user action where the user reasonably
expects the data to be shared.

## Content rating (IARC questionnaire)

Category: **Utility, Productivity, Communication, or Other**.

| Topic | Answer |
| --- | --- |
| Violence, fear, sexuality, language, drugs, crude humour | No |
| Gambling or simulated gambling | No |
| Users can interact or exchange content inside the app | No |
| Shares the user's location with others | No |
| Digital purchases | No |
| Is it a web browser or search engine | No |

Expected result: suitable for everyone (for example "Everyone" / "PEGI 3").

## App content

| Declaration | Answer |
| --- | --- |
| Privacy policy | URL where you host `store/privacy-policy.html` |
| Ads | No, the app contains no ads |
| App access | All functionality is available without special access |
| Target audience | 18 and over |
| News app | No |
| Government app | No |
| Health | No health features |
| Advertising ID | No |
| Financial features | **My app doesn't provide any financial features** |

On financial features: LikhLo only records amounts typed by the user. It offers
no loans, payments, transfers, banking, trading or advice. If the form at the
time you submit has an option that describes a personal record-keeping tool
better, choose that one. Do not select any lending option.
