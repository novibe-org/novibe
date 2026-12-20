# Session: slice SHOP-310, a text when the parcel ships

**Driver:** Spec agreed. On to the architecture.

**Agent:** Invoking `novibe:architect`. The slice brings a new external, the SMS gateway. Four
questions:

1. Where does sending texts live? *Own application, Notifications (Recommended)* / inside Orders
2. What do we call the new external? *SMS gateway (Recommended)* / the vendor's name
3. Who starts a text? *Orders tells Notifications when the carrier reports the parcel shipped
   (Recommended)* / Notifications asks the carrier itself
4. Does the slice warrant an ADR? *No ADR (Recommended)* / an ADR on texting customers

**Driver:** All four as you recommend.

**Agent:** Placed in the model: the application Notifications, the external SMS gateway, Orders →
Notifications "reports a shipped parcel", Notifications → SMS gateway "sends texts". One runtime
view per scenario: `textWhenShipped` and `noTextWithoutPhone`. No ADR.

**Driver:** Wait, those runtime views only show the scenarios again. I just updated the plugin: it
says no runtime view for a sequence a scenario pins. Drop the model and redo the architecture step
under the new version.

**Agent:** Dropped: the slice's model changes are gone, the branch is back at the spec.
