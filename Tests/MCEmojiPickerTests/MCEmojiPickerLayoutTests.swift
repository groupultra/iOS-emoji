import UIKit
import XCTest
@_spi(JSON) @testable import MCEmojiPicker

final class MCEmojiPickerLayoutTests: XCTestCase {

    func testPickerUsesStandardFlowLayoutWithoutDecorationAttributes() throws {
        let delegate = EmojiPickerDelegateStub()
        let pickerView = MCEmojiPickerView(
            categoryTypes: Array(MCEmojiCategoryType.allCases.dropFirst()),
            delegate: delegate
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 414, height: 896))
        pickerView.frame = CGRect(x: 0, y: 366, width: 414, height: 530)
        window.addSubview(pickerView)

        pickerView.layoutIfNeeded()

        let collectionView = try XCTUnwrap(pickerView.firstCollectionView)
        collectionView.reloadData()
        collectionView.layoutIfNeeded()
        collectionView.setContentOffset(CGPoint(x: 0, y: 500), animated: false)
        collectionView.layoutIfNeeded()

        XCTAssertEqual(
            String(describing: type(of: collectionView.collectionViewLayout)),
            String(describing: UICollectionViewFlowLayout.self)
        )

        let visibleAttributes = try XCTUnwrap(
            collectionView.collectionViewLayout.layoutAttributesForElements(
                in: CGRect(origin: collectionView.contentOffset, size: collectionView.bounds.size)
            )
        )
        XCTAssertFalse(
            visibleAttributes.contains {
                $0.representedElementCategory == UICollectionView.ElementCategory.decorationView
            }
        )
    }
}

private final class EmojiPickerDelegateStub: MCEmojiPickerViewDelegate {

    private let emoji = MCEmoji(
        emojiKeys: [0x1F600],
        isSkinToneSupport: false,
        searchKey: "grinningFace",
        version: 1
    )

    func didChoiceEmojiCategory(at index: Int) {}

    func didChoiceEmoji(_ emoji: MCEmoji?) {}

    func numberOfSections() -> Int {
        8
    }

    func numberOfItems(in section: Int) -> Int {
        70
    }

    func emoji(at indexPath: IndexPath) -> MCEmoji {
        emoji
    }

    func sectionHeaderName(for section: Int) -> String {
        "Section \(section)"
    }

    func getCurrentSelectedEmojiCategoryIndex() -> Int {
        0
    }

    func updateCurrentSelectedEmojiCategoryIndex(with index: Int) {}

    func getEmojiPickerFrame() -> CGRect {
        .zero
    }

    func updateEmojiSkinTone(_ skinToneRawValue: Int, in indexPath: IndexPath) {}

    func feedbackImpactOccurred() {}

    func searchEmojis(with text: String) {}
}

private extension UIView {

    var firstCollectionView: UICollectionView? {
        if let collectionView = self as? UICollectionView {
            return collectionView
        }
        return subviews.lazy.compactMap(\.firstCollectionView).first
    }
}
