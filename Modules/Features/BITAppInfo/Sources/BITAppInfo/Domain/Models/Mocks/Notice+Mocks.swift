#if DEBUG
import Foundation
@testable import BITCore

extension Notice: Mockable {
  public struct Mock {

    static let sample = Notice(
      id: "sample",
      sinceVersion: Version("1.0.0"),
      icon: Data("icon1".utf8),
      title: "title1",
      body: "body1",
      detailTitle: "detailTitle1",
      detailBody: "detailBody1")

    static let showIfNoEntry = Notice(
      id: "showIfNoEntryId",
      sinceVersion: Version("2.0.0"),
      icon: Data("icon2".utf8),
      title: "title2",
      body: "body2",
      detailTitle: "detailTitle2",
      detailBody: "detailBody2",
      showIfNoEntry: true)

    static let hiddenIfNoEntry = Notice(
      id: "hiddenIfNoEntryId",
      sinceVersion: Version("1.0.0"),
      icon: Data("icon3".utf8),
      title: "title3",
      body: "body3",
      detailTitle: "detailTitle3",
      detailBody: "detailBody3",
      showIfNoEntry: false)

    static let futureNotice = Notice(
      id: "futureNoticeId",
      sinceVersion: Version("3.0.0"),
      icon: Data("icon4".utf8),
      title: "title4",
      body: "body4",
      detailTitle: "detailTitle4",
      detailBody: "detailBody4")
  }
}
#endif
