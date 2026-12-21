using System.Windows.Forms;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using programm8;

namespace programm8.Tests
{
    [TestClass]
    public class UnitTest1
    {
        private const string Alphabet = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя";
        private Form1 form;

        [TestInitialize]
        public void SetUp()
        {
            Form1.x = 0;
            form = new Form1();
        }

        private void RunProcess(string text)
        {
            char[] strChar = text.ToCharArray();
            char[] alphabet = Alphabet.ToCharArray();
            for (int i = 0; i < strChar.Length; i++)
            {
                form.ProcessCharacter(Alphabet, strChar, alphabet, i);
            }
        }

        private ListBox GetListBox()
        {
            return (ListBox)form.Controls["listBox1"];
        }

        [TestMethod]
        public void ProcessCharacter_EmptyText_DoesNotCountLetters()
        {
            RunProcess("");
            Assert.AreEqual(0f, Form1.x);
            Assert.AreEqual(0, GetListBox().Items.Count);
        }

        [TestMethod]
        public void ProcessCharacter_RussianText_CountsLetters()
        {
            RunProcess("абв");
            Assert.AreEqual(3f, Form1.x);
            Assert.AreEqual(3, GetListBox().Items.Count);
            Assert.AreEqual('а', (char)GetListBox().Items[0]);
            Assert.AreEqual('б', (char)GetListBox().Items[1]);
            Assert.AreEqual('в', (char)GetListBox().Items[2]);
        }

        [TestMethod]
        public void ProcessCharacter_NonRussianText_DoesNotCountLetters()
        {
            RunProcess("a1!");
            Assert.AreEqual(0f, Form1.x);
            Assert.AreEqual(0, GetListBox().Items.Count);
        }

        [TestMethod]
        public void ProcessCharacter_MixedText_CountsOnlyRussianLetters()
        {
            RunProcess("а1");
            Assert.AreEqual(1f, Form1.x);
            Assert.AreEqual(1, GetListBox().Items.Count);
            Assert.AreEqual('а', (char)GetListBox().Items[0]);
        }

        [TestMethod]
        public void ProcessCharacter_UppercaseRussianLetter_DoesNotCount()
        {
            RunProcess("А");
            Assert.AreEqual(0f, Form1.x);
            Assert.AreEqual(0, GetListBox().Items.Count);
        }

        [TestMethod]
        public void ProcessCharacter_RepeatedCalls_ShouldNotAccumulate()
        {
            RunProcess("а");
            RunProcess("а");
            Assert.AreEqual(1f, Form1.x);
            Assert.AreEqual(1, GetListBox().Items.Count);
        }
    }
}
