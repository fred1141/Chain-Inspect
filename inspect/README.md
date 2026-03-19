#  ChainInspect

##  What is ChainInspect?

**ChainInspect** is a developer tool built on the Stacks blockchain. It lets you:

- Fetch and display live transaction details using the **Stacks API**
- **Annotate transactions on-chain** with labels, notes, and tags via a Clarity smart contract
- **Embed the widget** into any web app with a single script tag

---

##  Project Structure
```
chain-inspect/
├── contracts/
│   └── chain-inspect.clar
├── tests/
│   └── chain-inspect_test.ts
├── settings/
│   └── Devnet.toml
├── src/
│   ├── widget.js
│   ├── api.js
│   └── ui/
├── Clarinet.toml
├── package.json
└── README.md
```

---

##  Prerequisites

- Node.js v18+
- Clarinet v2+
- A Hiro Wallet for testnet interaction

---

##  Getting Started

### 1. Clone the repository
git clone https://github.com/fred1141/Chain-Inspect.git
cd chain-inspect

### 2. Install dependencies
npm install

### 3. Run the Clarinet console
clarinet console

### 4. Check contracts
clarinet check

### 5. Run tests
clarinet test

---

##  Smart Contract — `chain-inspect.clar`

| Function | Type | Description |
|---|---|---|
| `annotate-tx` | Public | Create a new annotation for a tx ID |
| `update-annotation` | Public | Edit label or note on an annotation |
| `add-tag` | Public | Add a tag to an annotated tx (max 5) |
| `delete-annotation` | Public | Remove an annotation you own |
| `get-annotation` | Read-only | Fetch annotation by owner + tx ID |
| `get-tag` | Read-only | Fetch a specific tag by index |
| `is-annotated` | Read-only | Check if a tx has been annotated |
| `get-total-annotations` | Read-only | Global count of all annotations |

### Error Codes

| Code | Meaning |
|---|---|
| `u100` | Annotation not found |
| `u101` | Annotation already exists |
| `u102` | Not authorized |
| `u103` | Label cannot be empty |
| `u104` | Maximum tags (5) reached |

---

##  Roadmap

- [ ] Clarity annotation contract (v1)
- [ ] Widget UI with Stacks.js wallet connect
- [ ] Testnet live demo
- [ ] Tag-based transaction filtering
- [ ] Public annotation feed (opt-in)
- [ ] Mainnet deployment